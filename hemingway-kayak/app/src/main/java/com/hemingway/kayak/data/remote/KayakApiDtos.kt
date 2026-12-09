package com.hemingway.kayak.data.remote

import com.squareup.moshi.JsonClass

@JsonClass(generateAdapter = true)
data class ApiResponse(val success: Boolean?, val message: String?, val error: String?)

@JsonClass(generateAdapter = true)
data class StartTrackingRequest(
    val tripId: String? = null,
    val latitude: Double,
    val longitude: Double
)

@JsonClass(generateAdapter = true)
data class StopTrackingRequest(
    val latitude: Double,
    val longitude: Double
)

@JsonClass(generateAdapter = true)
data class JoinRequest(
    val kayakId: String? = null
)

@JsonClass(generateAdapter = true)
data class RecordCatchRequest(
    val participantId: String,
    val species: String,
    val weight: Double,
    val latitude: Double?,
    val longitude: Double?,
    val photoUrl: String?
)

@JsonClass(generateAdapter = true)
data class TournamentRequest(
    val name: String,
    val description: String? = null,
    val type: String? = null,
    val maxParticipants: Int? = null,
    val startTime: String,
    val endTime: String,
    val locationName: String? = null,
    val startLat: Double? = null,
    val startLon: Double? = null
)

@JsonClass(generateAdapter = true)
data class KayakDto(
    val id: String,
    val userId: String? = null,
    val name: String,
    val type: String? = null,
    val length: Double? = null,
    val width: Double? = null,
    val weight: Double? = null,
    val maxCapacity: Double? = null,
    val material: String? = null,
    val propulsion: String? = null,
    val imageUrl: String? = null
)

@JsonClass(generateAdapter = true)
data class KayakRequest(
    val name: String,
    val type: String? = null,
    val length: Double? = null,
    val width: Double? = null,
    val weight: Double? = null,
    val maxCapacity: Double? = null,
    val material: String? = null,
    val propulsion: String? = null,
    val imageUrl: String? = null
)

@JsonClass(generateAdapter = true)
data class PushRegisterRequest(
    val token: String,
    val platform: String = "android"
)
