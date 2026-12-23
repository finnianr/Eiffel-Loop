# EiffelStudio project environment

from eiffel_loop.eiffel.dev_environ import *

ecf = 'eiffel.ecf'
build_info_path = "source/root/build_info.e"

# Desktop launcher
launcher = 'Eiffel-dev Tool'
terminal_title = 'Eiffel Development Tool'

# App launchers

grep = DESKTOP_ENTRY ("TOOL grep search")
grep.title = "Regular expression search"
grep.command = "el_eiffel -grep_search -ask_user_to_quit -output '$HOME/Desktop/Eiffel/grep_results.e' -sources %f"
grep.icon = "/usr/share/icons/Papirus/64x64/apps/avaloniailspy.svg"

app_launchers = [grep]

os.environ ['GTK_THEME'] = 'Mint-X-Dark'
#os.environ ['GTK_THEME'] = 'Mint-X-Teal-Custom:dark'
#os.environ ['GTK_THEME'] = 'Mint-X-Teal-Custom:light'


