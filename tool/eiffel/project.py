# EiffelStudio project environment

from eiffel_loop.eiffel.dev_environ import *

ecf = 'eiffel.ecf'
build_info_path = "source/root/build_info.e"

# Desktop launcher
launcher = ESTUDIO_LAUNCHER ('Eiffel-dev Tool')
launcher.title = 'Eiffel Development Tool'

# App launchers

grep = TOOLS_LAUNCHER ("TOOL grep search")
grep.title = "Regular expression search"
grep.command = "el_eiffel -grep_search -ask_user_to_quit -output '$HOME/Desktop/Eiffel/grep_results.e' -sources %f"
grep.icon = "/usr/share/icons/Papirus/64x64/apps/avaloniailspy.svg"

clean_spacing = TOOLS_LAUNCHER ("TOOL clean leading spaces")
clean_spacing.title = "Cleanup bad spacing"
clean_spacing.command = "el_eiffel -leading_space_cleaner -ask_user_to_quit -define EIFFEL_LOOP=$EIFFEL/library/Eiffel-Loop -sources %f"
clean_spacing.geometry = "140x50+100+100"
clean_spacing.icon = "/usr/share/icons/Mint-X/apps/96/bleachbit.svg"

metrics = TOOLS_LAUNCHER ("TOOL Codebase metrics")
metrics.title = "Codebase Metrics"
metrics.command = "el_eiffel -code_metrics -show_benchmarks -ask_user_to_quit -sources %f"
metrics.geometry = "140x50+100+100"
metrics.icon = "/usr/share/icons/hicolor/scalable/apps/libreoffice-chart.svg"

crypto = TOOLS_LAUNCHER ("TOOL Cryptography")
crypto.title = "Cryptography Shell"
crypto.command = "el_toolkit -crypto"
crypto.geometry = "140x50+100+100"
crypto.icon = "/usr/share/icons/Mint-X/apps/96/truecrypt.svg"

expand_links = TOOLS_LAUNCHER ("TOOL Expand links")
expand_links.title = "Expand wiki-markup source code links"
expand_links.command = "expand_eiffel-loop_links.sh -version 1.4.8 -cpu_percent 100 -in '%f'"
expand_links.geometry = "140x50+100+100"
expand_links.icon = "/usr/share/icons/Humanity/emblems/48/emblem-symbolic-link.svg"

check_links = TOOLS_LAUNCHER ("TOOL Note link checker")
check_links.title = "Checking class references in note links"
check_links.command = "el_eiffel -check_note_links -config '$EIFFEL/library/Eiffel-Loop/doc-config/config.pyx' -ask_user_to_quit -version 1.4.8 -cpu_percent 100"
check_links.geometry = "140x50+100+100"
check_links.icon = "/usr/share/icons/Mint-X/apps/96/checkbox.svg"

rename_class = TOOLS_LAUNCHER ("TOOL Rename class")
rename_class.title = "Global Class Rename"
rename_class.command = "el_eiffel -class_rename -sources %f"
rename_class.geometry = "140x50+100+100"
rename_class.icon = "/usr/share/icons/Mint-X/apps/96/gprename.svg"

update_github = TOOLS_LAUNCHER ("TOOL Update Github")
update_github.title = "Manage github.com/finnianr/Eiffel-Loop"
update_github.command = "el_eiffel -github_manager -config '$HOME/Desktop/Eiffel-X/github_config.pyx' -define EIFFEL_LOOP=$EIFFEL/library/Eiffel-Loop"
update_github.geometry = "140x50+100+100"
update_github.icon = "/usr/share/icons/Mint-X/apps/96/web-github.svg"

update_notes = TOOLS_LAUNCHER ("TOOL Update Notes")
update_notes.title = "Update Note Fields"
update_notes.command = "el_eiffel -note_editor -ask_user_to_quit -sources %f"
update_notes.geometry = "140x50+100+100"
update_notes.icon = "/usr/share/icons/Mint-X/apps/96/gnome-sticky-notes-applet.svg"

app_launchers = [
	grep, clean_spacing, metrics, crypto, expand_links, check_links,
	rename_class, update_github, update_notes
]

os.environ ['GTK_THEME'] = 'Mint-X-Dark'
#os.environ ['GTK_THEME'] = 'Mint-X-Teal-Custom:dark'
#os.environ ['GTK_THEME'] = 'Mint-X-Teal-Custom:light'


