# pavucontrol 6.1 ported to gtkmm-3.0 (glibmm-2.68 port, unofficial)

pavucontrol 6.1 upstream is written for gtkmm-4.0 and libsigc++ 3. This tree is
pavucontrol 6.1 ported to the **ported gtkmm 3.24.10** (API name gtkmm-3.0,
soname .so.1), which is built on glibmm-2.68 and pangomm-2.54 (cairomm-1.0
variant).

It is intended as a compatibility mode for systems that only ship GTK 3.
It is not an upstream version. It is not meant to be built against official
gtkmm 3 (glibmm-2.4 and libsigc++ 2).

# Port series

This is the first port in a series of three.

| Order | Project | Version | Change | Resulting API name |
| --- | --- | --- | --- | --- |
| 1 | pavucontrol | 6.1 | gtkmm 4 to gtkmm 3 | gtkmm-3.0 (gtkmm 3.24.10) |
| 2 | gtkmm | 3.24.10 | glibmm 2.54.0 to glibmm 2.70.0 | glibmm-2.68 |
| 3 | pangomm | 2.54.0 | cairomm 1.15.1 to cairomm 1.12.0 | cairomm-1.0 |

This tree is step 1. It needs the ported gtkmm 3.24.10 (step 2), which in turn
needs pangomm 2.54.0 with cairomm 1.12.0 (step 3). Read the gtkmm and pangomm
READMEs for the details of those ports.

# Requirements

* gtkmm-3.0 >= 3.24.10, the glibmm-2.68 port (see its README)
* pangomm-2.48 >= 2.54, the cairomm-1.0 variant (see its README)
* sigc++-3.0 (development files)
* libpulse and libpulse-mainloop-glib >= 5.0
* json-glib-1.0 (needed when libpulse has `pa_context_send_message_to_object`)
* libcanberra >= 0.16 (optional)
* gettext (msgfmt, xgettext, ...) and glib-compile-resources
* A C++17 compiler (tested with gcc 13)
* Meson >= 0.50 (tested with 1.3.x)

The build fails if the ported gtkmm is not installed, or if the official
gtkmm 3 development files are installed instead. The official package provides
the same pkg-config name and file names but a different ABI.

# Building

```
  $ meson setup --prefix /usr your_builddir .
  $ ninja -C your_builddir
  $ ninja -C your_builddir install
```

`lynx` is not required. The `lynx` option defaults to `false`, so the README
text file is not generated unless you pass `-Dlynx=true`.

# Changes from upstream pavucontrol 6.1

## Port from GTK 4 to GTK 3

* `meson.build` replaces the dependency `gtkmm-4.0` with `gtkmm-3.0 >= 3.24.10`.
* The `.ui` files (cardwidget, channelwidget, devicewidget, mainwindow,
  renamedialog, streamwidget) use the GTK 3 Builder format, with GTK 3 widget
  properties and child packing.
* The C++ sources and headers (cardwidget, channelwidget, devicewidget,
  mainwindow, minimalstreamwidget, pavuapplication, pavucontrol, rolewidget,
  sinkinputwidget, sinkwidget, sourceoutputwidget, sourcewidget,
  streamwidget) use gtkmm 3 widget and event APIs instead of GTK 4 ones.
* Context menus use `Gtk::Menu::popup_at_pointer()` from
  `signal_button_press_event()`.
* The `lynx` option defaults to `false`.

## Adaptations to the glibmm-2.68 port of gtkmm 3

The ported gtkmm uses libsigc++ 3 and glibmm-2.68, so this tree needs C++17
(its headers use `std::invoke`, `std::apply`, `std::optional` and
`std::is_base_of_v`) and follows the newer Pango and Gio enum names.

| File | Change | Reason |
| --- | --- | --- |
| `meson.build` | `cpp_std=c++17` | glibmm-2.68 and sigc++-3.0 headers require C++17 |
| `meson.build` | `dependency('sigc++-3.0')` | the ported gtkmm uses libsigc++ 3 |
| `src/pavucontrol.h` | `Pango::EllipsizeMode::END` | Pango enums follow the newer pangomm |
| `src/pavuapplication.cc` | `Gio::Application::Flags::HANDLES_COMMAND_LINE` | Gio enums follow glibmm-2.68 |
| `src/pavuapplication.cc` | `Gio::Application::OptionType::INT` and `BOOL` | same as above |
| `src/devicewidget.cc`, `src/streamwidget.cc` | `signal_button_press_event().connect(slot, true)` | signals that return a value need the `after` argument in the port, and `true` keeps the default of gtkmm 3 |

Gtk and Gdk enum names are unchanged in the port, so no other changes were needed.

# Known limitations

* The program links libsigc++ 3 and, through cairomm-1.0, libsigc++ 2 as well.
  Link order matters. libsigc-3.0 must come before libsigc-2.0, so use
  `pkg-config --libs gtkmm-3.0` and do not put cairomm in front of it. The
  reverse order can segfault in glibmm signals (see the pangomm README).
* Do not use cairomm APIs that take a sigc::slot.
* The compiler prints `GTimeVal is deprecated` warnings (12 in the test build)
  from the gtkmm headers. They are harmless.
* Look and behaviour follow GTK 3, not the GTK 4 interface of upstream 6.1.
* The experimental status of the gtkmm and pangomm ports applies to this
  program as well.

# Testing

Tested on Ubuntu 24.04 (gcc 13, Meson 1.3.2, Pango 1.52.1, glibmm 2.78,
sigc++ 3.6, cairomm 1.14). `meson setup` and `ninja` build 71 of 71 targets
with no errors.

# Notes for packagers

* Build requirements are the `sigc++-3.0` development files (not `sigc++-2.0`),
  the ported gtkmm-3.0 and pangomm-2.48.
* Do not install the distribution gtkmm3 or pangomm development packages next
  to the port. The file names are the same and the ABI is not.
