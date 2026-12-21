#! /usr/bin/env python

# Create a XDG desktop launcher for project in current folder on the desktop

#	author: "Finnian Reilly"
#	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
#	contact: "finnian at eiffel hyphen loop dot com"
#	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
#	date: "26 Dec 2026"
#	revision: "0.1"

import subprocess, sys, os

from eiffel_loop.distutils import dir_util
from eiffel_loop.os import path

from eiffel_loop.eiffel import project

#classes
from string import Template

def main():

	if path.exists ('project.py'):
		project_py = project.read_project_py ()
		vars_required = ['launcher', 'terminal_title']
		missing = [name for name in vars_required if not hasattr (project_py, name)]
		if missing:
			sys.stderr.write ("Missing required attributes in project.py: %s\n" % ", ".join (missing))
			return 1

		print ('Name: "%s"' % (project_py.launcher))
		launcher_path = path.expandvars ("$HOME/Desktop/%s.desktop" % project_py.launcher)
		icon_path = path.expandvars ("$ISE_EIFFEL/studio/bitmaps/png/logo.png")
		tab_profile='--tab-with-profile="Eiffel Project"'
		geometry = "--geometry 140x50+100+100"
		title = '--title "EiffelStudio: %s"' % project_py.terminal_title
		if path.exists (icon_path):
			print ("Icon=" + icon_path)
			desktop_entry = Desktop_template.substitute (
				name = project_py.launcher,
				project_path = os.getcwd (),
				tab_profile = tab_profile,
				ecf_name = project_py.ecf,
				geometry = geometry,
				title = title,
				icon_path = icon_path
			)
			f = open (launcher_path, 'w')
			f.write (desktop_entry)
			f.close ()
	else:
		print ("USAGE: install_estudio_launcher")
		print ("\t(Directory must have file: project.py)")

Desktop_template = Template (
r'''[Desktop Entry]
Comment=
Terminal=false
Name=${name}
Type=Application
Path=${project_path}
Exec=gnome-terminal ${tab_profile} --command="launch_estudio ${ecf_name}" ${geometry} ${title} ${tab_profile} --command="el_eiffel -project_manager"
Icon=${icon_path}''')


if __name__ == '__main__':
	sys.exit (main())
