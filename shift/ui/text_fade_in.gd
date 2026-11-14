@tool
class_name RichTextFadeIn
extends RichTextEffect

var bbcode := "fadein"

func _process_custom_fx(fx: CharFXTransform) -> bool:
    var start: float = fx.env.get("start", 0.0)
    var delay: float =fx.env.get("delay", 0.08)
    var fade: float = fx.env.get("fade", 0.4)
    var t := clampf((fx.elapsed_time - start - fx.relative_index * delay) / fade, 0.0, 1.0)
    fx.color.a *= t
    fx.offset.y = (1.0 - t) * 12.0 
    return true