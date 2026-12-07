note
	description: "[
		Abstraction for container quasi-conforming to ${LINEAR [TUPLE [ANY, ANY]]}
		and initializeable from key/value type:
		
			ARRAY [TUPLE [key: KEY; value: VALUE]]

	]"

	author: "Finnian Reilly"
	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
	contact: "finnian at eiffel hyphen loop dot com"

	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
	date: "2026-12-06 17:51:00 GMT (Sunday 6th December 2026)"
	revision: "1"

deferred class
	EL_LINEAR_KEY_VALUE_TUPLES [KEY, VALUE]

inherit
	ANY
		undefine
			copy, default_create, is_equal, out
		end

feature {NONE} -- Initialization

	make_from_array (array: like MANIFEST_ARRAY)
		deferred
		ensure
			same_items_as_array: same_items (array)
		end

feature -- Cursor movement

	start
		-- Move cursor to first position if any.
		deferred
		end

	forth
		deferred
		end

feature -- Contract support

	same_items (array: like MANIFEST_ARRAY): BOOLEAN
		-- `True' if key/value items in `array' exactly correspond to key/value items in current
		-- container. (same order and number)
		local
			i: INTEGER
		do
			Result := True
			from start; i := array.lower until not Result or after or i > array.upper loop
				if array.valid_index (i) and then attached item_tuple as tuple then
					Result := tuple.key = array [i].key and then tuple.value = array [i].value
				end
				forth; i := i + 1
			end
			if Result then
				Result := after and i = array.upper + 1
			end
		end

feature -- Access

	item_tuple: like MANIFEST_ARRAY.item
		require
			valid_item: not off
		deferred
		end

feature -- Status query

	after: BOOLEAN
		deferred
		end

	off: BOOLEAN
		deferred
		end

feature -- Type definitions

	MANIFEST_ARRAY: ARRAY [TUPLE [key: KEY; value: VALUE]]
		-- type of array used to initialize `Current' in `make_from_array' routine
		require
			never_called: False
		do
			create Result.make_empty
		end
end
