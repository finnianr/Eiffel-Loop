from eiffel_loop.test import *
from eiffel_loop.os import env as os_env

from eiffel_loop.eiffel import project
from eiffel_loop.eiffel.ecf import EIFFEL_CONFIG_FILE

os.chdir (path.normal ("../tool/toolkit"))

project_py = project.read_project_py ()

project.set_build_environment (project_py)
project_py.print_environ ()

config = EIFFEL_CONFIG_FILE (project_py.ecf)
config.set_export_paths ()

# config.print_export_path_dict ('var_names')

var_names = {
	'CAIRO_LIB' : 'Cairo-1.12.16',
	'C_EXPAT' : 'Expat',
	'C_IMAGE_UTILS' : 'image-utils',
	'C_LIB_CURL' : 'cURL',
	'C_NET_ADAPTOR' : 'network-adapter',
	'C_VTD2EIFFEL' : 'vtd2eiffel',
	'C_VTD_XML' : 'VTD-XML-2.7'
}

check_C_library_paths (var_names)
