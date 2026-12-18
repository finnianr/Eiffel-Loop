note
	description: "[
		Define environment variable by repurposing ECF variable element

		**PECF Input**

			environment:
				EXT_CPP_ID3LIB = "$EIFFEL/external/C++/id3lib*"
				EL_CPP_ID3LIB = "$EIFFEL_LOOP/contrib/C++/id3lib"

		**ECF output**

			<variable name = "export_EXT_CPP_ID3LIB" value = "$EIFFEL/external/C++/id3lib*"/>
			<variable name = "export_EL_CPP_ID3LIB" value = "$EIFFEL_LOOP/contrib/C++/id3lib"/>

	]"

	author: "Finnian Reilly"
	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
	contact: "finnian at eiffel hyphen loop dot com"

	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
	date: "2026-12-18 19:32:28 GMT (Friday 18th December 2026)"
	revision: "1"

class
	ENVIRONMENT_ECF_LINES

inherit
	GROUPED_ECF_LINES
		redefine
			Template
		end

create
	make

feature -- Access

	tag_name: STRING
		do
			Result := Name.variable
		end

feature {NONE} -- Constants

	Template: EL_TEMPLATE [STRING]
		once
			Result := "[
				$ELEMENT:
					name = export_$NAME; value = $VALUE
			]"
		end
end
