#! /usr/bin/env python

# Create a XDG desktop launcher for project in current folder on the desktop

#	author: "Finnian Reilly"
#	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
#	contact: "finnian at eiffel hyphen loop dot com"
#	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
#	date: "26 Dec 2026"
#	revision: "0.1"

import argparse, os, shutil, subprocess, sys
from pathlib import Path
from string import Template

from eiffel_loop.eiffel import project


def launcher_paths (name):
	desktop = Path.home () / 'Desktop'
	if shutil.which ('xdg-user-dir'):
		location = subprocess.check_output (['xdg-user-dir', 'DESKTOP'], text=True).strip ()
		if location:
			desktop = Path (location)
	data_home = os.environ.get ('XDG_DATA_HOME') or Path.home () / '.local/share'
	filename = name + '.desktop'
	return desktop / filename, Path (data_home) / 'applications' / filename


def main():
	parser = argparse.ArgumentParser (description='Install the EiffelStudio launcher for the current project.')
	parser.add_argument ('--remove', action='store_true', help='Remove the desktop and application menu entries')
	args = parser.parse_args ()

	if not Path ('project.py').is_file ():
		print ('Run this command in a directory containing project.py', file=sys.stderr)
		return 1

	project_py = project.read_project_py ()
	vars_required = ['launcher'] if args.remove else ['launcher', 'terminal_title']
	missing = [name for name in vars_required if not hasattr (project_py, name)]
	if missing:
		print ("Missing required attributes in project.py: %s" % ", ".join (missing), file=sys.stderr)
		return 1

	name = project_py.launcher
	if not name or Path (name).name != name or '\n' in name or '\r' in name:
		print ('Invalid launcher name in project.py', file=sys.stderr)
		return 1

	try:
		desktop, application = launcher_paths (name)
		for entry in (desktop, application):
			if entry.is_symlink ():
				raise ValueError ('Refusing to modify symbolic link %s' % entry)
			if entry.exists ():
				lines = entry.read_text (encoding='utf-8').splitlines ()
				if 'Path=' + os.getcwd () not in lines or not any (
					line.startswith ('Exec=gnome-terminal ') and 'launch_estudio ' in line for line in lines
				):
					raise ValueError ('File does not belong to this project: %s' % entry)

		if args.remove:
			for entry in (desktop, application):
				if entry.exists ():
					entry.unlink ()
					print ('Removed', entry)
		else:
			icon = Path (os.path.expandvars ('$ISE_EIFFEL/studio/bitmaps/png/logo.png'))
			content = Desktop_template.substitute (
				name = name, project_path = os.getcwd (),
				ecf_name = project_py.ecf,
				geometry = getattr (project_py, 'geometry', Default_geometry),
				title = project_py.terminal_title,
				icon_path = icon if icon.is_file () else 'applications-development'
			)
			for entry in (application, desktop):
				entry.parent.mkdir (parents=True, exist_ok=True)
				entry.write_text (content, encoding='utf-8')
				print ('Installed', entry)
			desktop.chmod (0o755)
			if not shutil.which ('gio') or subprocess.call (
				['gio', 'set', str (desktop), 'metadata::trusted', 'true'], stderr=subprocess.DEVNULL
			):
				print ('You may need to right-click the desktop icon and select Allow Launching.', file=sys.stderr)

		if application.parent.is_dir () and shutil.which ('update-desktop-database'):
			subprocess.run (['update-desktop-database', str (application.parent)], check=True)
	except (OSError, ValueError, subprocess.CalledProcessError) as error:
		print (error, file=sys.stderr)
		return 1
	return 0

Default_geometry = "140x50+100+50"

Desktop_template = Template (
r'''[Desktop Entry]
Comment=
Terminal=false
Name=${name}
Type=Application
Path=${project_path}
Exec=gnome-terminal --tab "--command=launch_estudio ${ecf_name}" --geometry ${geometry} --title "EiffelStudio: ${title}" --tab "--command=el_eiffel -project_manager"
Categories=Development;IDE;
Icon=${icon_path}
''')


if __name__ == '__main__':
	sys.exit (main())
