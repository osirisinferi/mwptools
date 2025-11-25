gnome = import('gnome')

deps = []
dopts = []
xopts = []
mwpv_args = []
fc_v_args = []

fc_libs=[]
fc_largs=[]
fc_cflags=[]

deps += dependency('glib-2.0')

dopts += '--define=USE_BING'

if host_machine.system() == 'linux'
  dopts += '--define=LINUX'
  deps += dependency('gudev-1.0')
  deps += dependency('gio-unix-2.0')
endif


if host_machine.system() == 'freebsd'
  dopts += '--define=FREEBSD'
endif

if host_machine.system() == 'dragonfly'
  dopts += '--define=DRAGONFLY'
endif

if host_machine.system() == 'illumos'
  dopts += '--define=ILLUMOS'
endif

if host_machine.system() == 'darwin'
  dopts += '--define=DARWIN'
endif

if host_machine.system() == 'windows'
  dopts += '--define=WINDOWS'
else
  dopts += '--define=UNIX'
endif

#dopts += '--define=FORCE_UNIX_ASYNC'

soupdep = dependency('libsoup-3.0')

speak = dependency('espeak-ng', required: false).found()
if speak
    xopts += 'USE_ESPEAK_NG'
else
  speak = dependency('espeak', required: false).found()
endif

if speak
  xopts += 'USE_ESPEAK'
endif

speak = dependency('speech-dispatcher', required: false).found()
if speak
  xopts += 'USE_SPEECHD'
endif

speak = dependency('flite', required: false).found()
if speak
  xopts += 'USE_FLITE'
endif

cursed = ['termcap', 'ncurses', 'ncursew', 'curses']
foreach c : cursed
  r = run_command('pkg-config', '--cflags', c, check: false)
  if r.returncode() == 0
    fc_cflags = r.stdout().strip().split()
    r = run_command('pkg-config', '--libs-only-l', c, check: false)
    if r.returncode() == 0
      fc_lstr = r.stdout().strip()
      r = run_command('pkg-config', '--libs-only-L', c, check: false)
      if r.returncode() == 0
        fc_largs = r.stdout().strip().split()
        if build_machine.system() == 'dragonfly'
          r = run_command('pkg-config', '--libs-only-other', c, check: false)
          if r.returncode() == 0
            fc_other = r.stdout().strip() #.split()
            q = fc_other.replace('-rpath ', '-L')
            fc_largs += q
          endif
        endif
        have_termcap = true
        fc_v_args += ['-D', 'USE_TERMCAP']
        fc_libs = fc_lstr.split()
        message('termcap c: [' + ' '.join(fc_cflags) + '] L: [' + ' '.join(fc_largs) + '] l: [' + ' '.join(fc_libs) + ']')
        break
      endif
    endif
  endif
endforeach

libm = meson.get_compiler('c').find_library('m', required : false)
deps += libm

gotrim = ''
gook = false
golang = find_program('go', required: false)
if golang.found()
  r = run_command('go', 'version', check: true)
  if r.returncode() != 0
    error('failed to get go version')
  else
    govers = r.stdout().strip()
    go1 = govers.split()
    go2 = go1[2].split('.')
    if go2.length() > 1
      gotrim = '-trimpath'
      gminor = go2[1].to_int()
      if gminor < 17
        message('Go compiler is too old, consider installing the latest vendor compiler')
      else
        gook = true
        r = run_command('go', 'mod', 'tidy', check: true)
        message('go mod tidy ' +  r.returncode().to_string())
      endif
    endif
  endif
endif
