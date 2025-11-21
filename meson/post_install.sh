#!/usr/bin/env bash

# Ugly, but necesary to force getting correct build info
rm -f ${MESON_BUILD_ROOT}/src/mwp/_mwpvers.h

INSTDIR=${MESON_INSTALL_PREFIX}
if [ -n "$DESTDIR" ] ; then
  INSTDIR=${DESTDIR}/${MESON_INSTALL_PREFIX}
fi

ln -f ${INSTDIR}/bin/fc-get  ${INSTDIR}/bin/fc-set

# Fixup Debian libraries in ~/.local
#case $INSTDIR in
#  */.local)
#    for ARCH in x86_64 aarch64 riscv64 ; do
#      if [ -e $INSTDIR/lib/${ARCH}-linux-gnu ] ; then
#	mv $INSTDIR/lib/${ARCH}-linux-gnu/libmwpvlib.* $INSTDIR/lib/
#      fi
#    done
#    ;;
#esac
