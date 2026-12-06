note
	description: "Facility routines to check the validity of a ${DATE_TIME_CODE}"

	author: "Finnian Reilly"
	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
	contact: "finnian at eiffel hyphen loop dot com"

	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
	date: "2026-12-05 09:25:24 GMT (Saturday 5th December 2026)"
	revision: "1"

class
	EL_CODE_VALIDITY_CHECKER

inherit
	CODE_VALIDITY_CHECKER
		redefine
			is_code
		end

feature -- Preconditions

	is_code (s: READABLE_STRING): BOOLEAN
		local
			sg: EL_STRING_GENERAL_ROUTINES
		do
			if s.count = 3 and then sg.super_readable_8 (s).has_upper then
				Result := Precursor (s.as_lower)
			else
				Result := Precursor (s)
			end
		end

end
