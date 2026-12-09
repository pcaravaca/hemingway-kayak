// Package firebase inicializa el cliente de Firebase Cloud Messaging a partir de
// la clave de servicio (FCM_SERVICE_ACCOUNT_PATH) y envía mensajes a varios
// tokens de dispositivo.
//
// Si la variable no está definida, Client() devuelve error y el push queda
// deshabilitado: el servidor arranca igual, sin notificaciones.
package firebase

import (
	"context"
	"fmt"
	"log"
	"os"
	"sync"

	firebase "firebase.google.com/go"
	"firebase.google.com/go/messaging"
	"google.golang.org/api/option"
)

var (
	once     sync.Once
	client   *messaging.Client
	initErr  error
)

// Client devuelve el cliente de FCM. La inicialización se hace una sola vez;
// si falla (o falta la clave) se cachea el error para no repetir intentos.
func Client() (*messaging.Client, error) {
	once.Do(func() {
		path := os.Getenv("FCM_SERVICE_ACCOUNT_PATH")
		if path == "" {
			initErr = fmt.Errorf("FCM_SERVICE_ACCOUNT_PATH no está definido")
			log.Printf("[firebase] %v — push deshabilitado", initErr)
			return
		}

		app, err := firebase.NewApp(context.Background(), nil, option.WithCredentialsFile(path))
		if err != nil {
			initErr = fmt.Errorf("inicializando Firebase: %w", err)
			log.Printf("[firebase] %v", initErr)
			return
		}

		client, initErr = app.Messaging(context.Background())
		if initErr != nil {
			client = nil
			log.Printf("[firebase] no se pudo obtener el cliente de messaging: %v", initErr)
		}
	})

	if client == nil {
		return nil, initErr
	}
	return client, nil
}

// SendTokens envía el mismo mensaje a todos los tokens indicados y devuelve el
// resultado por token (success/error) para poder limpiar los inválidos.
func SendTokens(ctx context.Context, tokens []string, title, body string, data map[string]string) (*messaging.BatchResponse, error) {
	c, err := Client()
	if err != nil {
		return nil, err
	}

	msg := &messaging.MulticastMessage{
		Tokens: tokens,
		Notification: &messaging.Notification{
			Title: title,
			Body:  body,
		},
		Data: data,
	}

	return c.SendMulticast(ctx, msg)
}