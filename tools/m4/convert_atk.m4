# Local minimal replacement for atkmm's convert_atk.m4 (the atkmm API is not built).
_CONVERSION(`AtkObject*',`Glib::RefPtr<Atk::Object>',`Glib::wrap($3)')
_CONVERSION(`Glib::RefPtr<Atk::Object>',`AtkObject*',__CONVERT_REFPTR_TO_P)
