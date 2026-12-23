#! /usr/bin/env python

# Install application desktop launchers defined in project.py

#	author: "Finnian Reilly"
#	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
#	contact: "finnian at eiffel hyphen loop dot com"
#	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
#	date: "26 Dec 2026"
#	revision: "0.1"

import argparse, os, sys
from pathlib import Path

from eiffel_loop.eiffel import project

def main():

	if not Path ('project.py').is_file ():
		print ('Run this command in a directory containing project.py', file=sys.stderr)
		return 1

	project_py = project.read_project_py ()
	vars_required = ['app_launchers']
	missing = [name for name in vars_required if not hasattr (project_py, name)]
	if missing:
		print ("Missing required attributes in project.py: %s" % ", ".join (missing), file=sys.stderr)
		return 1

	for entry in project_py.app_launchers:
		entry.display ()

if __name__ == '__main__':
	sys.exit (main())
