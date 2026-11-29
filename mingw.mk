
##### BUILD can be DEBUG or RELEASE.
#
BUILD = RELEASE

HV3_POLIPO = /home/billa/polipo/hv3_polipo.exe

##### Version of and path to the Tcl installation to use.
#
TCLVERSION = 86
TCL = /mingw64

##### Flags passed to the C-compiler to link to Tcl.
#
# TCLLIB = -L$(TCL)/lib -ltclstub$(TCLVERSION) -ltkstub$(TCLVERSION)
TCLLIB = -L$(TCL)/lib -ltcl$(TCLVERSION) -ltk$(TCLVERSION) -ltclstub$(TCLVERSION) -ltkstub$(TCLVERSION)

##### Extra libraries used by Tcl on Linux. These flags are only required to
#     staticly link Tcl into an executable
#
# TCLLIB_DEBUG += -L/usr/X11R6/lib/ -lX11 -ldl -lm

BCC = x86_64-w64-mingw32-gcc
CC = gcc

CFLAGS_RELEASE = -O2 -DNDEBUG 
CFLAGS_DEBUG   = -g -DTKHTML_ENABLE_PROFILE
CFLAGS = $(CFLAGS_$(BUILD))
CFLAGS += -DUSE_TCL_STUBS=1 -DUSE_TK_STUBS=1

##### The name of the shared library file to build.
#
SHARED_LIB_DEBUG = libTkhtml3.0g.dll
SHARED_LIB_RELEASE = libTkhtml3.0.dll
SHARED_LIB = $(SHARED_LIB_$(BUILD))

##### Command to build a shared library from a set of object files. The
#     command executed will be:
# 
#         $(MKSHLIB) $(OBJS) $(TCLSTUBSLIB) -o $(SHARED_LIB)
#
MKSHLIB = $(CC) -shared -static-libgcc -static-libstdc++
TCLSTUBSLIB =  "$(TCL)/lib/libtclstub$(TCLVERSION).a" 
TCLSTUBSLIB += "$(TCL)/lib/libtkstub$(TCLVERSION).a" 
TCLSTUBSLIB += -LC:/Tcl/lib

##### Commands to run tclsh on the build platform (to generate C files
#     to be passed to $(CC) from tcl scripts).
#
TCLSH = tclsh

##### Strip the shared library
#
STRIP_RELEASE = strip
STRIP_DEBUG = true
STRIP = $(STRIP_$(BUILD))

# NOTE: This must be a 64-bit tclkit. The /mingw64 toolchain configured
#     below builds a x86-64 libTkhtml3.0.dll, which a 32-bit runtime
#     cannot load (hv3-win32.exe would start and exit immediately).
STARKITRT = /home/billa/tclkit-win64-8.6.3.exe
MKSTARKIT = $(STARKITRT) /home/billa/sdx.kit wrap

##### Javascript library - libquickjs.a
#
JS_SHARED_LIB = libTclqjs.dll

JSLIB   = /home/billa/quickjs/libquickjs.a $(TCL)/lib/libwinpthread.a
JSFLAGS = -I/home/billa/quickjs

#
# End of configuration section.
###########################################################################

default: binaries hwish

hv3-win32.exe: hv3_img.kit
	cp $(STARKITRT) starkit_runtime
	rm -f hv3_img.bin
	timeout -k 10 20 $(MKSTARKIT) hv3_img.bin -runtime ./starkit_runtime > sdx_wrap.log 2>&1 || true
	@grep -q "updates applied" sdx_wrap.log || { echo "ERROR: sdx wrap failed" >&2 ; cat sdx_wrap.log >&2 ; exit 1 ; }
	@cat sdx_wrap.log
	@test -s hv3_img.bin
	mv hv3_img.bin hv3-win32.exe
	chmod 644 hv3-win32.exe

###############################################################################

##### Top of the Tkhtml source tree - the directory with this file in it.
#
TOP = $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

include $(TOP)/main.mk

