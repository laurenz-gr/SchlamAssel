extends RefCounted
class_name PostMortem

## Kurzdiagnose nach dem Rennen: Warum lief es gut/schlecht?
static func build_lines(
	track: TrackData,
	participant: AsselData,
	participant_index: int,
	final_order: Array[int],
	event_kinds: PackedStringArray
) -> PackedStringArray:
	var lines := PackedStringArray()
	var safe_track := track if track != null else TrackData.new()
	if participant == null:
		lines.append(TranslationServer.translate("POST_MORTEM_TIP"))
		return lines
	var rank := final_order.find(participant_index) + 1
	if rank <= 0:
		rank = final_order.size()
	lines.append(TranslationServer.translate("POST_MORTEM_RANK") % [rank, final_order.size(), participant.localized_name()])

	if safe_track.humidity > 0.65 and participant.moisture_affinity < 0.45:
		lines.append(TranslationServer.translate("POST_MORTEM_HUMIDITY_HIGH"))
	if safe_track.humidity < 0.4 and participant.moisture_affinity > 0.7:
		lines.append(TranslationServer.translate("POST_MORTEM_HUMIDITY_LOW"))

	if safe_track.surface_type == TrackData.SurfaceType.BARK and participant.surface_affinity_bark >= 0.75:
		lines.append(TranslationServer.translate("POST_MORTEM_SURFACE_BARK"))
	if safe_track.surface_type == TrackData.SurfaceType.GRAVEL and participant.surface_affinity_gravel < 0.5:
		lines.append(TranslationServer.translate("POST_MORTEM_SURFACE_GRAVEL"))
	if safe_track.surface_type == TrackData.SurfaceType.CARDBOARD and participant.cornering < 4.8:
		lines.append(TranslationServer.translate("POST_MORTEM_SURFACE_CARDBOARD"))

	if participant.moisture_affinity > 0.7 and event_kinds.has("heat"):
		lines.append(TranslationServer.translate("POST_MORTEM_EVENT_HEAT"))
	if event_kinds.has("gravel"):
		lines.append(TranslationServer.translate("POST_MORTEM_EVENT_GRAVEL"))
	if event_kinds.has("pack"):
		lines.append(TranslationServer.translate("POST_MORTEM_EVENT_PACK"))

	if lines.size() < 4:
		lines.append(TranslationServer.translate("POST_MORTEM_TIP"))
	return lines
