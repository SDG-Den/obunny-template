# Educational bundles

The Educational apps page provides application bundles for age ranges within
the 6 to 14 range:

- Age 6 to 8: GCompris, Tux Paint and SuperTux.
- Age 9 to 11: GCompris, Tux Paint, Anki and Krita.
- Age 12 to 14: Anki, Krita, Inkscape and GIMP.

Each bundle is a switch. Enabling a bundle adds its applications to the shared
keyed application registry and the drawer allow-list automatically, installs
them through `desktop.obunny.apps`, and deduplicates applications shared
between bundles. Disabling a bundle removes its applications from the
allow-list. The parent does not configure the drawer separately for
educational apps.
