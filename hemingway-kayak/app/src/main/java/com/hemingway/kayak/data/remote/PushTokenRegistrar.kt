package com.hemingway.kayak.data.remote

import android.util.Log
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Empareja el token de FCM del dispositivo con el usuario en el backend
 * (POST /api/v1/push/register). Sin esto el servidor no puede enviar push.
 */
@Singleton
class PushTokenRegistrar @Inject constructor(
    private val client: BackendClient,
    private val tokenStore: TokenStore
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    /** Registra el token guardado (útil al entrar con una sesión ya existente). */
    suspend fun registerCurrent() {
        tokenStore.fcmToken?.let { register(it) }
    }

    /** Guarda el token y lo empareja con el usuario logueado. */
    suspend fun register(token: String) {
        tokenStore.fcmToken = token
        runCatching { client.api.registerDevice(PushRegisterRequest(token = token, platform = PLATFORM_ANDROID)) }
            .onFailure { Log.w(TAG, "No se pudo registrar el token FCM", it) }
    }

    /** Avisa al backend y limpia la sesión local. No lanza excepciones: un fallo de red no debe impedir cerrar sesión. */
    fun unregister() {
        val token = tokenStore.fcmToken
        if (token == null) {
            tokenStore.clear()
            return
        }
        scope.launch {
            runCatching { client.api.unregisterDevice(PushRegisterRequest(token = token, platform = PLATFORM_ANDROID)) }
                .onFailure { Log.w(TAG, "No se pudo desregistrar el token FCM", it) }
            tokenStore.clear()
        }
    }

    companion object {
        private const val TAG = "PushRegistrar"
        const val PLATFORM_ANDROID = "android"
    }
}