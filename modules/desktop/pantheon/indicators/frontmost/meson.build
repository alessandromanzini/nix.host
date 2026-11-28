project('wingpanel-indicator-frontmost', 'vala', 'c', version: '0.1.0')

wingpanel_dep = dependency('wingpanel')

# Wingpanel loads indicators from its own directory. Resolve it against this
# package's prefix, so the module installs into $out and not into Wingpanel's.
indicators_dir = wingpanel_dep.get_variable(
  'indicatorsdir',
  pkgconfig_define: ['libdir', get_option('prefix') / get_option('libdir')],
)

shared_module(
  'frontmost',
  'Indicator.vala',
  dependencies: [
    dependency('glib-2.0'),
    dependency('gio-unix-2.0'),
    dependency('gtk+-3.0'),
    wingpanel_dep,
  ],
  install: true,
  install_dir: indicators_dir,
)