extends Node
# Emoji-Ersatzschrift: Im Browser (und auf manchen Handys) gibt es keine System-Emojis,
# dann zeigt das Spiel nur Kaestchen. Die Schrift enthaelt nur die Emojis, die im Spiel vorkommen
# (assets/fonts/NotoColorEmoji-Auswahl.ttf, Noto Color Emoji, SIL Open Font License).
# Neue Emojis im Spiel: Schrift neu schneiden (siehe docs/web_version.md).

const EMOJI := "res://assets/fonts/NotoColorEmoji-Auswahl.ttf"

func _init() -> void:
	var emoji: Font = load(EMOJI) as Font
	if emoji == null:
		return
	var basis: Font = ThemeDB.fallback_font
	if basis != null:
		var liste: Array[Font] = basis.fallbacks.duplicate()
		liste.append(emoji)
		basis.fallbacks = liste
