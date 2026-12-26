#! /usr/bin/env python

# Create a XDG desktop launcher for project in current folder on the desktop

#	author: "Finnian Reilly"
#	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
#	contact: "finnian at eiffel hyphen loop dot com"
#	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
#	date: "26 Dec 2026"
#	revision: "0.1"

import argparse, subprocess, sys
from pathlib import Path

from eiffel_loop.eiffel import project
from eiffel_loop.os.desktop import ESTUDIO_LAUNCHER


def main():
	parser = argparse.ArgumentParser (description='Install the EiffelStudio launcher for the current project.')
	parser.add_argument ('--remove', action='store_true', help='Remove the desktop launcher')
	args = parser.parse_args ()

	if not Path ('project.py').is_file ():
		print ('Run this command in a directory containing project.py', file=sys.stderr)
		return 1

	project_py = project.read_project_py ()
	launcher = getattr (project_py, 'launcher', None)
	if not isinstance (launcher, ESTUDIO_LAUNCHER):
		print ('project.py must define launcher as an ESTUDIO_LAUNCHER instance', file=sys.stderr)
		return 1

	try:
		launcher.project_path = str (Path (project_py.__file__).parent)
		if args.remove:
			launcher.remove ()
		else:
			launcher.install ()
	except (OSError, ValueError, subprocess.CalledProcessError) as error:
		print (error, file=sys.stderr)
		return 1
	return 0

if __name__ == '__main__':
	sys.exit (main())
