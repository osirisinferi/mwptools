fdlsrcs = files('flashdl.vala')
fdldeps = [deps,
	   dependency('gio-2.0'),
           meson.get_compiler('vala').find_library('posix'),
           meson.get_compiler('vala').find_library('linux'),
	  ]

fdl_v_args = []
if termcap.found()
   th = meson.get_compiler('c').has_header('termcap.h',
     args: ['-I/usr/local/include/ncurses'],
     )
   if th
     if 'USE_TERMCAP' not in fc_v_args
       fcdeps += termcap
       fc_v_args += ['-D', 'USE_TERMCAP']
       vcargs += ['-I/usr/local/include/ncurses']
       fc_largs =  '-L/usr/local/lib/'
       message('fc-get TERMCAP')
     endif
   endif
endif
