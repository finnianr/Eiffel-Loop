note
	description: "Code used by the DATE/TIME to STRING conversion"

	author: "Finnian Reilly"
	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
	contact: "finnian at eiffel hyphen loop dot com"

	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
	date: "2026-12-05 09:56:24 GMT (Saturday 5th December 2026)"
	revision: "1"

class
	EL_DATE_TIME_CODE

inherit
	DATE_TIME_CODE
		undefine
			is_code
		redefine
			set_value
		end

	EL_CODE_VALIDITY_CHECKER

create
	make

feature -- Element Change

	set_value (v: READABLE_STRING)
		local
			sg: EL_STRING_GENERAL_ROUTINES
		do
			if v.count = 3 and then sg.super_readable_8 (v).has_upper then
				Precursor (v.as_lower)
			else
				Precursor (v)
			end
		end

end
