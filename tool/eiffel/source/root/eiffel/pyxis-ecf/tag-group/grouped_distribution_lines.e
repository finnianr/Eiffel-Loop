note
	description: "[
		Expand a `windows_distribution:' or `unix_distribution:' group into external objects.
		These object are not actually linked into the application but act as information
		so that the Eiffel-Loop SCons build system can copy shared object files into package locations 
		for distribution with the application.
		
		**EXAMPLE**
		
			windows_distribution:
				object:
					location = "$ISE_LIBRARY\\studio\\spec\$ISE_PLATFORM\\bin\\libcurl.dll"
					depends_1 = "$ISE_LIBRARY\\studio\\spec\$ISE_PLATFORM\\bin\\libeay32.dll"
					depends_2 = "$ISE_LIBRARY\\studio\\spec\$ISE_PLATFORM\\bin\\ssleay32.dll"
					copy = "$location"
					description:
						"Windows DLL for mteiffel_curl.lib"

		**BECOMES**

			external_object:
				location = "$ISE_LIBRARY\\studio\\spec\$ISE_PLATFORM\\bin\\libcurl.dll"
				description:
					"Windows DLL for mteiffel_curl.lib"
				condition:
					shared = true; platform = windows; copy = "$location"
					depends_1 = "$ISE_LIBRARY\\studio\\spec\$ISE_PLATFORM\\bin\\libeay32.dll"
					depends_2 = "$ISE_LIBRARY\\studio\\spec\$ISE_PLATFORM\\bin\\ssleay32.dll"

	]"

	author: "Finnian Reilly"
	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
	contact: "finnian at eiffel hyphen loop dot com"

	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
	date: "2026-12-22 16:08:34 GMT (Tuesday 22nd December 2026)"
	revision: "1"

class
	GROUPED_DISTRIBUTION_LINES

inherit
	ARRAYED_LIST [STRING]
		rename
			make as make_list
		end

	PYXIS_ECF_CONSTANTS

create
	make

feature {NONE} -- Initialization

	make (a_platform: STRING; a_indent: INTEGER)
		do
			make_list (6)
			platform := a_platform
			indent := a_indent
			create dependencies.make (2)
			create output_line.make_empty
		end

feature -- Status query

	is_finished: BOOLEAN

feature -- Element change

	set_from_line (a_line: STRING; line: EL_PYXIS_LINE)
		-- Keep the next element separate from the parser's reusable line during condition expansion.
		local
			equal_index: INTEGER
		do
			wipe_out
			equal_index := line.index_of_equals
			if line.is_element and then line.indent_count <= indent then
				emit_condition
				is_finished := True
				extend (a_line)

			elseif line.indent_count = indent + 1 and then line.is_element
				and then a_line.substring (line.start_index, line.end_index - 1) ~ Name.object
			then
				emit_condition
				object_open := True
				output_line.share (a_line)
				output_line.tab_left
				output_line.insert_prefix (External_prefix)
				extend (output_line)

			elseif line.indent_count = indent + 2 and then equal_index > 0
				and then not line.is_comment and then line.first_name_matches (Name.copy_, equal_index)
			then
				copy_line := a_line.twin

			elseif line.indent_count = indent + 2 and then equal_index > 0
				and then a_line.substring_index (Depends_prefix, line.start_index) = line.start_index
			then
				dependencies.extend (a_line.twin)
			else
				if line.indent_count > indent then
					line.tab_left
				end
				extend (line)
			end
		end

feature {NONE} -- Implementation

	emit_condition
		-- Append the condition after the description and before the next sibling.
		local
			tabs: STRING
		do
			if object_open then
				create tabs.make_filled ('%T', indent + 1)
				extend (tabs + "condition:")
				extend (tabs + "%Tshared = true; platform = " + platform)
				if attached copy_line as assignment then
					extend (assignment)
					copy_line := Void
				end
				across dependencies as dependency loop
					extend (dependency)
				end
				dependencies.wipe_out
				object_open := False
			end
		end

feature {NONE} -- Internal attributes

	platform: STRING

	indent: INTEGER

	output_line: EL_PYXIS_LINE

	object_open: BOOLEAN

	copy_line: detachable STRING

	dependencies: ARRAYED_LIST [STRING]

feature {NONE} -- Constants

	Depends_prefix: STRING = "depends_"

end
