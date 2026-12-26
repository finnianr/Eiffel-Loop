#! /usr/bin/env python

# Install application desktop launchers defined in project.py

#	author: "Finnian Reilly"
#	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
#	contact: "finnian at eiffel hyphen loop dot com"
#	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
#	date: "26 Dec 2026"
#	revision: "0.1"

import argparse, sys
from pathlib import Path

from eiffel_loop.eiffel import project

def main():
	parser = argparse.ArgumentParser (description='Install application launchers defined in project.py')
	parser.add_argument ('--name', help='Install only the launcher with this exact name')
	parser.add_argument ('directory', type=Path, help='Destination directory for desktop files')
	args = parser.parse_args ()

	if not Path ('project.py').is_file ():
		print ('Run this command in a directory containing project.py', file=sys.stderr)
		return 1

	project_py = project.read_project_py ()
	entries = getattr (project_py, 'app_launchers', None)
	if entries is None:
		print ('Missing app_launchers in project.py', file=sys.stderr)
		return 1

	if args.name is not None:
		entries = [entry for entry in entries if entry.name == args.name]
		if len (entries) != 1:
			print ('Expected one launcher named "%s", found %d' % (args.name, len (entries)), file=sys.stderr)
			return 1

	try:
		for entry in entries:
			name = entry.name
			if not name or Path (name).name != name or '\n' in name or '\r' in name:
				raise ValueError ('Invalid launcher name: %r' % name)
			entry.install (args.directory / (name + '.desktop'))
	except (OSError, ValueError) as error:
		print (error, file=sys.stderr)
		return 1
	return 0

if __name__ == '__main__':
	sys.exit (main())
