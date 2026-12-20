# gtkmm

This is gtkmm, the C++ API for GTK.

# General information

gtkmm-3.0 and gtkmm-4.0 are different parallel-installable ABIs.
This file describes gtkmm-3.0.

Web site
 - https://gtkmm.gnome.org

Download location
 - https://download.gnome.org/sources/gtkmm

Reference documentation
 - https://gnome.pages.gitlab.gnome.org/gtkmm

The documentation on the web describes gtkmm-4.0.
If you want documentation of gtkmm-3.0, download a tarball.
Tarballs contain reference documentation. In tarballs generated with Meson,
see the untracked/docs/reference/html directory.

Discussion on GNOME's discourse forum
 - https://discourse.gnome.org/tag/cplusplus
 - https://discourse.gnome.org/c/platform

Git repository
 - https://gitlab.gnome.org/GNOME/gtkmm

Bugs can be reported to
 - https://gitlab.gnome.org/GNOME/gtkmm/issues

Patches can be submitted to
 - https://gitlab.gnome.org/GNOME/gtkmm/merge_requests

# Building

Whenever possible, you should use the official binary packages approved by the
supplier of your operating system, such as your Linux distribution.

## Building on Windows

See [README.win32](README.win32.md)

## Building from a release tarball

Extract the tarball and go to the extracted directory.
```
  $ tar xf gtkmm-@GTKMM_VERSION@.tar.xz
  $ cd gtkmm-@GTKMM_VERSION@
```
It's easiest to build with Meson if the tarball was made with Meson,
and to build with Autotools if the tarball was made with Autotools.
Then you don't have to use maintainer-mode.

How do you know how the tarball was made? If it was made with Meson,
it contains files in untracked/gdk/gdkmm/, untracked/gtk/gtkmm/ and
other subdirectories of untracked/.

### Building from a tarball with Meson

Don't call the builddir 'build'. There is a directory called 'build' with
files used by Autotools.
```
  $ meson setup --prefix /some_directory --libdir lib your_builddir .
  $ cd your_builddir
```

If the tarball was made with Autotools, you must enable maintainer-mode.
```
  $ meson configure -Dmaintainer-mode=true
```

Then, regardless of how the tarball was made, run the build.
```
  $ ninja
  $ ninja install
```
You can run the tests like so.
```
  $ ninja test
```

### Building from a tarball with Autotools

If the tarball was made with Autotools, configure it directly.
```
  $ ./configure --prefix=/some_directory
```
If the tarball was made with Meson, you must enable maintainer-mode.
```
  $ ./autogen.sh --prefix=/some_directory
```

Then, regardless of how the tarball was made, run the build.
```
  $ make
  $ make install
```
You can build the examples and tests, and run some of the tests, like so.
```
  $ make check
```

## Building from git

Building from git can be difficult, so you should prefer building from
a release tarball unless you need to work on the gtkmm code itself.

jhbuild can be a good help
- https://gitlab.gnome.org/GNOME/jhbuild
- https://wiki.gnome.org/Projects/Jhbuild
- https://gnome.pages.gitlab.gnome.org/jhbuild

### Building from git with Meson

Maintainer-mode is enabled by default when you build from a git clone.

Don't call the builddir 'build'. There is a directory called 'build' with
files used by Autotools.
```
  $ meson setup --prefix /some_directory --libdir lib your_builddir .
  $ cd your_builddir
  $ ninja
  $ ninja install
```
You can run the tests like so.
```
  $ ninja test
```
You can create a tarball like so.
```
  $ ninja dist
```

### Building from git with Autotools
```
  $ ./autogen.sh --prefix=/some_directory
  $ make
  $ make install
```
You can build the examples and tests, and run some of the tests, like so.
```
  $ make check
```
You can create a tarball like so.
```
  $ make distcheck
```
or
```
  $ make dist
```

# Port to glibmm-2.68 (>= 2.70.0) - EXPERIMENTAL

This is the second port in a series of three. The series exists so that
pavucontrol 6.1 can run on systems that only ship GTK 3.

| Order | Project | Version | Change | Resulting API name |
| --- | --- | --- | --- | --- |
| 1 | pavucontrol | 6.1 | gtkmm 4 to gtkmm 3 | gtkmm-3.0 (gtkmm 3.24.10) |
| 2 | gtkmm | 3.24.10 | glibmm 2.54.0 to glibmm 2.70.0 | glibmm-2.68 |
| 3 | pangomm | 2.54.0 | cairomm 1.15.1 to cairomm 1.12.0 | cairomm-1.0 |

This tree is step 2. It upgrades gtkmm 3.24.10 from glibmm 2.54.0 (glibmm-2.4)
to glibmm 2.70.0 (glibmm-2.68). pavucontrol 6.1 (step 1) builds on this tree,
and this tree builds on pangomm 2.54.0 (step 3).

## Requirements

* glibmm and giomm >= 2.70 (glibmm-2.68)
* pangomm-2.48 >= 2.54 (cairomm-1.0 variant, see the pangomm README)
* libsigc++ 3
* A C++17 compiler
* Meson

Build with Meson only. Autotools and MSVC files are not ported.
atkmm is disabled and unsupported.

## API differences from gtkmm 3

* Glib::RefPtr is std::shared_ptr, and slots are sigc::slot<R(Args)>.
* Signals that return a value need connect(slot, after).
* Pango, Gio and Glib enums follow the newer dependencies.
  Gtk and Gdk enum names are unchanged.
* PixbufAnimationIter::advance() takes const GTimeVal&.
* These properties are removed, so use the getters and setters instead.
  Screen "font-options", "surface" (CellRendererPixbuf, Image),
  Image "icon-set" and Widget "style".

## Known limitations

The library links libsigc++ 3, while cairomm-1.0 uses libsigc++ 2.
Link order matters. libsigc-3.0 must come before libsigc-2.0, so use
`pkg-config --libs gtkmm-3.0` and do not put cairomm in front of it.
Do not use cairomm APIs that take a sigc::slot.
The pangomm README explains the full rules.
