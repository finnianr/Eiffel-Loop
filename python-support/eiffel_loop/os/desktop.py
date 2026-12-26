# Desktop launchers for GNOME Terminal

import os, shutil, subprocess, sys
from abc import ABC, abstractmethod
from pathlib import Path
from string import Template

def install_desktop_entry (entry, content):
	if entry.is_symlink ():
		raise ValueError ('Refusing to modify symbolic link %s' % entry)
	entry.parent.mkdir (parents=True, exist_ok=True)
	entry.write_text (content, encoding='utf-8')
	print ('Installed', entry)
	entry.chmod (0o755)
	if not shutil.which ('gio') or subprocess.call (
		['gio', 'set', str (entry), 'metadata::trusted', 'true'], stderr=subprocess.DEVNULL
	):
		print ('You may need to right-click the desktop icon and select Allow Launching.', file=sys.stderr)

# Classes

class DESKTOP_ENTRY (ABC):
	Template = Template ('''[Desktop Entry]
Comment=${title}
Terminal=false
Name=${name}
${path_field}Exec=${exec_command}
Type=Application
Icon=${icon}
''')

	project_path = None

	def __init__ (self, name):
		self.name = name
		self.title = name
		self.geometry = '140x50+100+50'

	@staticmethod
	def _quoted_argument (value):
		# Escape for the Exec argument parser, then for the desktop file itself.
		for char in ('\\', '"', '`', '$'):
			value = value.replace (char, '\\' + char)
		return value.replace ('\\', '\\\\')

	def display (self):
		print (self._content (), end='')

	def _content (self):
		return self.Template.substitute (
			name = self.name, title = self.title, icon = self.icon,
			path_field = 'Path=%s\n' % self.project_path if self.project_path else '',
			exec_command = self._exec_command ()
		)

	@abstractmethod
	def _exec_command (self):
		pass

	def launcher_path (self):
		name = self.name
		if not isinstance (name, str) or not name or Path (name).name != name or '\n' in name or '\r' in name:
			raise ValueError ('Invalid launcher name')

		desktop = Path.home () / 'Desktop'
		if shutil.which ('xdg-user-dir'):
			location = subprocess.check_output (['xdg-user-dir', 'DESKTOP'], text=True).strip ()
			if location:
				desktop = Path (location)
		return desktop / (name + '.desktop')

	def _checked_path (self, entry_path):
		entry = self.launcher_path () if entry_path is None else Path (os.path.expandvars (entry_path)).expanduser ()
		if entry.is_symlink ():
			raise ValueError ('Refusing to modify symbolic link %s' % entry)
		if entry.exists ():
			lines = entry.read_text (encoding='utf-8').splitlines ()
			if not self._matches_entry (lines):
				raise ValueError ('File does not belong to this launcher: %s' % entry)
		return entry

	def _matches_entry (self, lines):
		return ('[Desktop Entry]' in lines and 'Name=' + self.name in lines
			and any (line.startswith ('Exec=gnome-terminal ') for line in lines))

	def install (self, entry_path = None):
		install_desktop_entry (self._checked_path (entry_path), self._content ())

	def remove (self, entry_path = None):
		entry = self._checked_path (entry_path)
		if entry.exists ():
			entry.unlink ()
			print ('Removed', entry)

class TOOLS_LAUNCHER (DESKTOP_ENTRY):
	Exec_template = Template ('gnome-terminal${command} --geometry ${geometry} --title="${terminal_title}"')

	def __init__ (self, name):
		super ().__init__ (name)
		self.command = ''
		self.icon = '/usr/share/icons/Mint-X/apps/scalable/flightgear.svg'

	def _matches_entry (self, lines):
		return super ()._matches_entry (lines) and not any (line.startswith ('Path=') for line in lines)

	def _exec_command (self):
		command = os.path.expandvars (self.command)
		return self.Exec_template.substitute (
			geometry = self.geometry,
			command = ' --command="%s"' % self._quoted_argument (command) if command else '',
			terminal_title = self._quoted_argument (self.title)
		)

class ESTUDIO_LAUNCHER (DESKTOP_ENTRY):
	Exec_template = Template (
		'gnome-terminal --tab "--command=launch_estudio ${ecf_name}" --geometry ${geometry} '
		'--title "EiffelStudio: ${title}" --tab --title "Manage project: ${ecf_name}" '
		'"--command=el_eiffel -project_manager"'
	)

	def __init__ (self, name, ecf = None):
		super ().__init__ (name)
		if ecf is None:
			files = [item for item in Path.cwd ().glob ('*.ecf') if item.is_file ()]
			if len (files) != 1:
				raise ValueError ('Specify the ECF file when the project directory has zero or multiple .ecf files')
			ecf = files [0].name
		self.ecf = ecf
		self.project_path = os.getcwd ()
		icon = os.path.expandvars ('$ISE_EIFFEL/studio/bitmaps/png/logo.png')
		self.icon = icon if os.path.isfile (icon) else 'applications-development'

	def _matches_entry (self, lines):
		return (super ()._matches_entry (lines) and 'Path=' + self.project_path in lines
			and any (line.startswith ('Exec=gnome-terminal ') and 'launch_estudio ' in line for line in lines))

	def _exec_command (self):
		return self.Exec_template.substitute (
			ecf_name = self._quoted_argument (self.ecf), geometry = self.geometry,
			title = self._quoted_argument (self.title)
		)
