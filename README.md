# pangomm

This is pangomm, a C++ API for Pango.

# General information

pangomm-1.4 and pangomm-2.48 are different parallel-installable ABIs.
This file describes pangomm-2.48.

Web site
 - https://www.gtkmm.org

Download location
 - https://download.gnome.org/sources/pangomm

Reference documentation
 - https://gnome.pages.gitlab.gnome.org/pangomm

Tarballs contain reference documentation. In tarballs generated with Meson,
see the untracked/docs/reference/html directory.

Discussion on GNOME's discourse forum
 - https://discourse.gnome.org/tag/cplusplus
 - https://discourse.gnome.org/c/platform

Git repository
 - https://gitlab.gnome.org/GNOME/pangomm

Bugs can be reported to
 - https://gitlab.gnome.org/GNOME/pangomm/issues

Patches can be submitted to
 - https://gitlab.gnome.org/GNOME/pangomm/merge_requests

# Building

Whenever possible, you should use the official binary packages approved by the
supplier of your operating system, such as your Linux distribution.

## Building on Windows

See [README.win32](README.win32.md)

## Building from a release tarball

Extract the tarball and go to the extracted directory.
```
  $ tar xf pangomm-@PANGOMM_VERSION@.tar.xz
  $ cd pangomm-@PANGOMM_VERSION@
```

It's easiest to build with Meson if the tarball was made with Meson,
and to build with Autotools if the tarball was made with Autotools.
Then you don't have to use maintainer-mode.

How do you know how the tarball was made? If it was made with Meson,
it contains files in untracked/pango/pangomm/ and other subdirectories
of untracked/.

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

## Building from git

Building from git can be difficult, so you should prefer building from
a release tarball unless you need to work on the pangomm code itself.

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
You can create a tarball like so.
```
  $ make distcheck
```
or
```
  $ make dist
```

# Port to cairomm-1.0 (>= 1.12.0) - EXPERIMENTAL

This is the third port in a series of three. The series exists so that
pavucontrol 6.1 can run on systems that only ship GTK 3.

| Order | Project | Version | Change | Resulting API name |
| --- | --- | --- | --- | --- |
| 1 | pavucontrol | 6.1 | gtkmm 4 to gtkmm 3 | gtkmm-3.0 (gtkmm 3.24.10) |
| 2 | gtkmm | 3.24.10 | glibmm 2.54.0 to glibmm 2.70.0 | glibmm-2.68 |
| 3 | pangomm | 2.54.0 | cairomm 1.15.1 to cairomm 1.12.0 | cairomm-1.0 |

This tree is step 3. It downgrades pangomm 2.54.0 (API name pangomm-2.48)
from cairomm 1.15.1 to cairomm 1.12.0 (cairomm-1.0). The ported gtkmm 3.24.10
(step 2) builds on this tree, and pavucontrol 6.1 (step 1) builds on gtkmm.

This tree uses glibmm-2.68 (libsigc++-3.0), while cairomm-1.0 uses
libsigc++-2.0. Both libsigc++ libraries export symbols with the same names.
Three rules follow from that.

1. Include the glibmm and pangomm headers BEFORE the cairomm headers.
2. When linking, libsigc-3.0 must appear before libsigc-2.0. Use
   `pkg-config --libs pangomm-2.48` and do not put cairomm in front of it.
   The reverse order causes segfaults in glibmm signals.
3. Do not use cairomm APIs that take a sigc::slot
   (write_to_png_stream, create_for_stream).

## Pango versions

The pango requirement has been lowered to >= 1.50.0. On older pango versions,
FontMap::reload_font() (requires 1.52) and Item::get_char_offset() (requires 1.54)
are not available. Build with -Dmaintainer-mode=false, because regenerating
from the .hg files removes these version guards.
