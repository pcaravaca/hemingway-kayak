package services

import (
	"context"
	"database/sql"
	"log"
	"strings"
	"time"

	"github.com/gofiber/fiber/v2"

	"hemingway-kayak-web/internal/middleware"
	"hemingway-kayak-web/pkg/firebase"
)

// PushService guarda los tokens FCM de los dispositivos y envía notificaciones.
type PushService struct {
	db *sql.DB
}

func NewPushService(db *sql.DB) *PushService {
	return &PushService{db: db}
}

type pushRegisterRequest struct {
	Token    string `json:"token"`
	Platform string `json:"platform"`
}

// RegisterDevice vincula el token FCM del dispositivo al usuario autenticado.
// Un usuario puede tener varios dispositivos; el mismo token nunca se duplica.
func (s *PushService) RegisterDevice(c *fiber.Ctx) error {
	userID := middleware.UserID(c)

	var req pushRegisterRequest
	if err := c.BodyParser(&req); err != nil {
		return fiber.NewError(fiber.StatusBadRequest, "Cuerpo inválido")
	}
	req.Token = strings.TrimSpace(req.Token)
	if req.Token == "" {
		return fiber.NewError(fiber.StatusBadRequest, "El token es requerido")
	}
	if req.Platform == "" {
		req.Platform = "android"
	}

	now := time.Now()
	_, err := s.db.ExecContext(c.Context(), `
		INSERT INTO push_tokens (token, user_id, platform, created_at, updated_at)
		VALUES ($1, $2::uuid, $3, $4, $4)
		ON CONFLICT (token) DO UPDATE
		SET user_id = EXCLUDED.user_id,
		    platform = EXCLUDED.platform,
		    updated_at = EXCLUDED.updated_at`,
		req.Token, userID, req.Platform, now)
	if err != nil {
		log.Printf("[push] registrar token: %v", err)
		return fiber.NewError(fiber.StatusInternalServerError, "No se pudo guardar el token")
	}

	return c.JSON(fiber.Map{"ok": true})
}

// UnregisterDevice elimina un token (logout o desinstalación).
func (s *PushService) UnregisterDevice(c *fiber.Ctx) error {
	var req pushRegisterRequest
	if err := c.BodyParser(&req); err != nil {
		return fiber.NewError(fiber.StatusBadRequest, "Cuerpo inválido")
	}
	req.Token = strings.TrimSpace(req.Token)
	if req.Token == "" {
		return fiber.NewError(fiber.StatusBadRequest, "El token es requerido")
	}

	if _, err := s.db.ExecContext(c.Context(), `DELETE FROM push_tokens WHERE token = $1`, req.Token); err != nil {
		log.Printf("[push] eliminar token: %v", err)
		return fiber.NewError(fiber.StatusInternalServerError, "No se pudo eliminar el token")
	}

	return c.JSON(fiber.Map{"ok": true})
}

// SendToUser envía el mensaje a todos los dispositivos del usuario y devuelve
// cuántos se entregaron. Los tokens que FCM rechaza como inválidos se borran.
func (s *PushService) SendToUser(ctx context.Context, userID, title, body string, data map[string]string) (int, error) {
	userID = strings.TrimSpace(userID)
	if userID == "" {
		return 0, nil
	}

	rows, err := s.db.QueryContext(ctx, `SELECT token FROM push_tokens WHERE user_id = $1::uuid`, userID)
	if err != nil {
		return 0, err
	}
	defer rows.Close()

	var tokens []string
	for rows.Next() {
		var t string
		if err := rows.Scan(&t); err != nil {
			return 0, err
		}
		tokens = append(tokens, t)
	}
	if err := rows.Err(); err != nil {
		return 0, err
	}
	if len(tokens) == 0 {
		return 0, nil
	}

	resp, err := firebase.SendTokens(ctx, tokens, title, body, data)
	if err != nil {
		return 0, err
	}

	sent := 0
	invalid := make([]string, 0, len(resp.Responses))
	for i, r := range resp.Responses {
		if r.Success {
			sent++
			continue
		}
		if r.Error != nil {
			log.Printf("[push] fallo token %d: %v", i, r.Error)
			// FCM devuelve códigos como UNREGISTERED/INVALID_ARGUMENT cuando el
			// token ya no es válido (app desinstalada, token rotado, etc.).
			msg := r.Error.Error()
			if strings.Contains(msg, "UNREGISTERED") || strings.Contains(msg, "INVALID_ARGUMENT") || strings.Contains(msg, "NOT_FOUND") {
				invalid = append(invalid, tokens[i])
			}
		}
	}

	if len(invalid) > 0 {
		if _, err := s.db.ExecContext(ctx, `DELETE FROM push_tokens WHERE token = ANY($1::text[])`, invalid); err != nil {
			log.Printf("[push] limpiar tokens inválidos: %v", err)
		}
	}

	return sent, nil
}

// SendTest envía una notificación de prueba al usuario autenticado: sirve para
// verificar de punta a punta la configuración de FCM en el servidor.
func (s *PushService) SendTest(c *fiber.Ctx) error {
	userID := middleware.UserID(c)

	sent, err := s.SendToUser(c.Context(), userID, "Hemingway Kayak", "Si ves esta notificación, el push funciona.", map[string]string{
		"type": "test",
	})
	if err != nil {
		log.Printf("[push] test: %v", err)
		return fiber.NewError(fiber.StatusServiceUnavailable, "Push no disponible: "+err.Error())
	}

	return c.JSON(fiber.Map{"ok": true, "sent": sent})
}