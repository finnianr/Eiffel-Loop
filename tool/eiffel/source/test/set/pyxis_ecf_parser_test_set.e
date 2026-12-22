note
	description: "Test class ${PYXIS_ECF_PARSER}"

	author: "Finnian Reilly"
	copyright: "Copyright (c) 2001-2022 Finnian Reilly"
	contact: "finnian at eiffel hyphen loop dot com"

	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
	date: "2025-05-07 10:28:39 GMT (Wednesday 7th May 2025)"
	revision: "52"

class
	PYXIS_ECF_PARSER_TEST_SET

inherit
	EL_FILE_DATA_TEST_SET

	SHARED_EIFFEL_LOOP

create
	make

feature {NONE} -- Initialization

	make
		-- initialize `test_table'
		do
			make_named (<<
				["backwards_compatibility",	agent test_backwards_compatibility],
				["c_externals_path",				agent test_c_externals_path],
				["eiffel2java_pecf",				agent test_eiffel2java_pecf],
				["eiffel_pecf",					agent test_eiffel_pecf],
				["excluded_value_conditions",	agent test_excluded_value_conditions],
				["graphical_pecf",				agent test_graphical_pecf],
				["id3_tags_pecf",					agent test_id3_tags_pecf],
				["tag_lib_pecf",					agent test_tag_lib_pecf],
				["image_utils_pecf",				agent test_image_utils_pecf],
				["es_curl_pecf",					agent test_es_curl_pecf]
			>>)
		end

feature -- Tests

	test_backwards_compatibility
		-- PYXIS_ECF_PARSER_TEST_SET.backwards_compatibility
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT
		do
			Memory.collection_off
			ecf_xdoc := new_ecf_xdoc ("library/override/ES-vision2.pecf")
			assert_parsed_xdoc (ecf_xdoc)
		end

	test_c_externals_path
		-- PYXIS_ECF_PARSER_TEST_SET.c_externals_path
		-- library/image-utils.pecf
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT; count: INTEGER
			condition, location, l_xpath, copy_value, platform: STRING
		do
			ecf_xdoc := new_ecf_xdoc ("library/image-utils.pecf")
			assert_parsed_xdoc (ecf_xdoc)

			create location.make_empty
			condition := "condition/platform/@value='windows'"
			across ecf_xdoc.context_list (Xpath.external_object #$ [condition]) as target loop
				count := count + 1
				if count = 2 then
					location := @ target.node ["location"]
				end
			end
			assert ("valid_location", count = 2 and location.ends_with ("libcairo-2.dll"))

			l_xpath := "/system/target/external_object [condition/custom [@name='shared']/@value='true']"
			count := 0
			across ecf_xdoc.context_list (l_xpath) as external_object loop
				count := count + 1
				lio.put_labeled_string ("Description", @ external_object.node.query ("description").as_string)
				lio.put_new_line
				copy_value := @ external_object.node.query (Xpath.custom_value #$ ["copy"])
				inspect count
					when 1, 3 then
						assert ("copy is $location", copy_value ~ "$location")
					when 2 then
						assert ("copy is $location", copy_value ~ "$CAIRO_LIB/spec/$ISE_PLATFORM/*.dll")
				end
				platform := @ external_object.node.query ("condition/platform/@value")
				inspect count
					when 1, 2 then
						assert ("platform is windows", platform ~ "windows")
					when 3 then
						assert ("platform is unix", platform ~ "unix")
				end
			end
			assert ("shared external_object count = 3", count = 3)

			count := 0; location.wipe_out
			across ecf_xdoc.context_list (Xpath.external_include #$ ["unix"]) as target loop
				count := count + 1
				if count = 4 then
					location := @ target.node ["location"]
				end
			end
			assert ("valid_location", count = 4 and location.ends_with ("glib-2.0/include"))
		end

	test_eiffel2java_pecf
		-- PYXIS_ECF_PARSER_TEST_SET.eiffel2java_pecf
		note
			testing: "[
				covers/{WRITEABLE_LIBRARIES_ECF_LINES}.set_from_line,
				covers/{LIBRARIES_ECF_LINES}.set_from_line,
				covers/{RENAMING_MAP_ECF_LINES}.set_from_line,
				covers/{CLUSTER_TREE_ECF_LINES}.set_from_line,
				covers/{PLATFORM_FILE_RULE_ECF_LINES}.set_from_line,
				covers/{SYSTEM_ECF_LINES}.set_from_line,
				covers/{XML_ROUTINES_IMP}.is_namespace_aware_file
			]"
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT; file_rule_count, windows_count: INTEGER
			schema_location, platform_value, exclude_value, library_target: STRING
		do
			ecf_xdoc := new_ecf_xdoc ("library/eiffel2java.pecf")
			assert_parsed_xdoc (ecf_xdoc)

			create library_target.make_empty
			across ecf_xdoc.context_list ("/system[@name='EL_eiffel2java']") as system loop
				library_target := @ system.node ["library_target"]
				assert ("library_target = EL_eiffel2java", library_target ~ "EL_eiffel2java")
			end
			assert ("library_target found", library_target.count > 0)

			assert ("6 libraries", library_count (ecf_xdoc) = 6)
			across ecf_xdoc.context_list ("//file_rule") as rule loop
				platform_value := @ rule.node.query ("condition/platform/@value")
				exclude_value := @ rule.node.query ("exclude/text()")
				assert ("valid platform", Valid_platforms.has (platform_value))
				assert ("valid unix exclude", platform_value ~ "unix" implies exclude_value ~ "/imp_mswin$")
				assert ("valid windows exclude", platform_value ~ "windows" implies exclude_value ~ "/imp_unix$")
				file_rule_count := file_rule_count + 1
			end
			assert ("file rule count", file_rule_count = 2)

			across ecf_xdoc.context_list ("//library [condition/platform/@value='windows']") as library loop
				assert ("WEL regedit", @ library.node.query ("@name").as_string_8 ~ "EL_wel_regedit")
				windows_count := windows_count + 1
			end
			assert ("windows platform condition count", windows_count = 1)

			if attached ecf_xdoc.find_node ("//library [@name='eiffel2java']") as library then
				across Renaming_table as class_alias loop
					assert ("valid new_name", library.query (Xpath.renaming_new_name #$ [@ class_alias.key]).as_string_8 ~ class_alias)
				end
				assert ("is eiffel2java", library ["name"].as_string ~ "eiffel2java")
			else
				assert ("eiffel2java library found", False)
			end
			if attached ecf_xdoc.query ("/system/target/cluster[@name='Java']/@location").as_string_8 as location then
				assert ("Java cluster", location.ends_with ("Java"))
			end

			assert ("valid default namespace", ecf_xdoc.namespace_table ["default"].ends_with ("xml/configuration-1-16-0"))
			assert ("valid xsi namespace", ecf_xdoc.namespace_table ["xsi"].ends_with ("XMLSchema-instance"))

			ecf_xdoc.set_namespace_key ("xsi")
			schema_location := ecf_xdoc.query ("@xsi:schemaLocation")
			assert ("valid xsi:schemaLocation", schema_location.ends_with ("configuration-1-16-0.xsd"))
		end

	test_eiffel_pecf
		-- PYXIS_ECF_PARSER_TEST_SET.eiffel_pecf
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT; sub_cluster_count, writeable_count: INTEGER
			name, location: STRING; has_i18n: BOOLEAN
		do
			ecf_xdoc := new_ecf_xdoc ("tool/eiffel/eiffel.pecf")
			assert_parsed_xdoc (ecf_xdoc)

			assert ("22 libraries", library_count (ecf_xdoc) = 23)
			if attached ecf_xdoc.context_list ("//cluster [@recursive='true']") as list then
				assert ("4 recursive", list.count = 4)
			end
			across ecf_xdoc.context_list ("/system/target/cluster [@name='test_common']") as cluster loop
				across @ cluster.node.context_list ("cluster") as sub_cluster loop
					name := @ sub_cluster.node ["name"]
					location := @ sub_cluster.node ["location"]
					assert ("valid sub cluster", location.ends_with (name) and location.starts_with ("$|"))
					sub_cluster_count := sub_cluster_count + 1
				end
			end
			assert ("2 sub clusters", sub_cluster_count = 2)
			across ecf_xdoc.context_list ("//library[@readonly='false']") as writeable loop
				if @ writeable.node ["name"].as_string_8 ~ "EL_i18n" then
					assert ("precondition true", @ writeable.node.query ("option/assertions/@precondition").as_string_8 ~ "true")
					has_i18n := True
				end
				writeable_count := writeable_count + 1
			end
			assert ("has EL_i18n", has_i18n)
			assert ("17 writeable", writeable_count = 18)

			if attached ecf_xdoc.find_node ("/system/target/variable[@name='eapml_limb_type']") as variable then
				assert ("is natural_32", variable ["value"].as_string_8 ~ "natural_32")
			else
				assert ("found variable eapml_limb_type", False)
			end
			if attached ecf_xdoc.find_node ("/system/target/cluster[@name='test_common']") as cluster then
				assert ("is source/common", cluster ["location"].as_string_8.ends_with ("source/common"))
			else
				assert ("found test_common cluster", False)
			end
			assert ("is console-application.ecf", has_precompile (ecf_xdoc, "console-application.ecf"))
		end

	test_es_curl_pecf
		-- PYXIS_ECF_PARSER_TEST_SET.es_curl_pecf
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT; bin_dir: STRING
		do
			ecf_xdoc := new_ecf_xdoc ("library/override/ES-cURL.pecf")
			assert_distribution_count (ecf_xdoc, 1)
			bin_dir := "$ISE_LIBRARY\studio\spec\$ISE_PLATFORM\bin\"
			assert_distribution_object (
				ecf_xdoc, bin_dir + "libcurl.dll", "Windows DLL for mteiffel_curl.lib", "windows", "$location",
				<< bin_dir + "libeay32.dll", bin_dir + "ssleay32.dll" >>
			)
		end

	test_excluded_value_conditions
		-- PYXIS_ECF_PARSER_TEST_SET.excluded_value_conditions
		-- override/ES-cURL.ecf
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT; attribute_test: STRING
			count: INTEGER
		do
			ecf_xdoc := new_ecf_xdoc ("library/override/ES-cURL.pecf")
			assert_parsed_xdoc (ecf_xdoc)

			across Condition_count_table as condition_count loop
				attribute_test := @ condition_count.key; count := 0
				across ecf_xdoc.context_list (Xpath.external_object #$ [attribute_test]) as list loop
					count := count + 1
				end
				lio.put_integer_field (attribute_test, count)
				lio.put_new_line
				assert ("valid count " + attribute_test, count = condition_count)
			end
		end

	test_graphical_pecf
		-- PYXIS_ECF_PARSER_TEST_SET.graphical_pecf
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT; l_xpath: STRING
			location_steps: EL_PATH_STEPS
		do
			ecf_xdoc := new_ecf_xdoc ("example/graphical/graphical.pecf")
			assert_parsed_xdoc (ecf_xdoc)

			assert ("20 libraries", library_count (ecf_xdoc) = 20)
			across ("__unnamed_debug__, wel_gdi_references, win_dispatcher").split (',') as name loop
				name.left_adjust
				assert ("debug false", ecf_xdoc.query (Xpath.named_option #$ ["debug", name]).as_string_8 ~ "false")
			end
			across ("export_class_missing, vjrv").split (',') as name loop
				name.left_adjust
				assert ("warning false", ecf_xdoc.query (Xpath.named_option #$ ["warning", name]).as_string_8 ~ "false")
			end
			across <<
				"address_expression", "array_optimization", "dynamic_runtime",
				"exception_trace", "inlining", "line_generation" >> as name
			loop
				assert ("false", ecf_xdoc.query (Xpath.setting #$ [name]).as_string_8 ~ "false")
			end
			across ("check_vape, dead_code_removal, console_application").split (',') as name loop
				name.left_adjust
				assert ("true", ecf_xdoc.query (Xpath.setting #$ [name]).as_string_8 ~ "true")
			end
			assert ("true", ecf_xdoc.query (Xpath.setting #$ ["concurrency"]).as_string_8 ~ "thread")

			across Library_table as ecf_name loop
				l_xpath := Xpath.library_location #$ [@ ecf_name.key]
				location_steps := ecf_xdoc.query (l_xpath).as_file_path
				assert ("is library path", location_steps.item (2).same_string_general ("library"))
				assert (@ ecf_name.key, location_steps.base.same_string_general (ecf_name))
			end
			assert ("is GUI-application.ecf", has_precompile (ecf_xdoc, "GUI-application.ecf"))
		end

	test_id3_tags_pecf
		-- PYXIS_ECF_PARSER_TEST_SET.id3_tags_pecf
		note
			testing: "[
				covers/{PYXIS_ECF_PARSER}.call_state_procedure,
				covers/{ENVIRONMENT_ECF_LINES}.set_from_line,
				covers/{CLUSTER_TREE_ECF_LINES}.set_from_line,
				covers/{SYSTEM_ECF_LINES}.set_from_line
			]"
		do
			assert_valid_externals ("library/ID3-tags.pecf", "", 5, 4, 6)
		end

	test_image_utils_pecf
		-- PYXIS_ECF_PARSER_TEST_SET.image_utils_pecf
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT
		do
			ecf_xdoc := new_ecf_xdoc ("library/image-utils.pecf")
			assert_distribution_count (ecf_xdoc, 3)
			assert_distribution_object (
				ecf_xdoc, "$(C_IMAGE_UTILS)/spec/$(ISE_PLATFORM)/elimageutils.dll",
				"Windows implementation of C interface <image-utils.h>", "windows", "$location", No_dependencies
			)
			assert_distribution_object (
				ecf_xdoc, "$(CAIRO_LIB)/spec/$(ISE_PLATFORM)/libcairo-2.dll",
				"Cairo DLL's for Windows", "windows", "$CAIRO_LIB/spec/$ISE_PLATFORM/*.dll", No_dependencies
			)
			assert_distribution_object (
				ecf_xdoc, "$(C_IMAGE_UTILS)/spec/$(ISE_PLATFORM)/libelimageutils.so",
				"Unix implementation of C interface <image-utils.h>", "unix", "$location", No_dependencies
			)
		end

	test_tag_lib_pecf
		-- PYXIS_ECF_PARSER_TEST_SET.tag_lib_pecf
		note
			testing: "[
				covers/{PYXIS_ECF_PARSER}.call_state_procedure,
				covers/{ENVIRONMENT_ECF_LINES}.set_from_line,
				covers/{CLUSTER_TREE_ECF_LINES}.set_from_line,
				covers/{SYSTEM_ECF_LINES}.set_from_line
			]"
		do
			assert_valid_externals ("library/TagLib.pecf", "ISE_LIBRARY", 1, 1, 9)
		end

feature {NONE} -- Implementation

	assert_distribution_count (ecf_xdoc: EL_XML_DOC_CONTEXT; expected: INTEGER)
		do
			assert_parsed_xdoc (ecf_xdoc)
			assert ("no windows wrapper", ecf_xdoc.context_list ("//windows_distribution").count = 0)
			assert ("no unix wrapper", ecf_xdoc.context_list ("//unix_distribution").count = 0)
			assert ("shared object count", ecf_xdoc.context_list (
				Xpath.external_object #$ ["condition/custom[@name='shared']/@value='true'"]
			).count = expected)
		end

	assert_distribution_object (
		ecf_xdoc: EL_XML_DOC_CONTEXT; location, description_text, platform, copy_value: STRING; dependencies: ARRAY [STRING]
	)
		local
			key: STRING
		do
			if attached ecf_xdoc.find_node (Xpath.external_object #$ ["@location='" + location + "'"]) as obj then
				assert ("description", obj.query ("description/text()").as_string_8 ~ description_text)
				assert ("one condition", obj.context_list ("condition").count = 1)
				assert ("platform", obj.query ("condition/platform/@value").as_string_8 ~ platform)
				assert ("shared", obj.query (Xpath.custom_value #$ ["shared"]).as_string_8 ~ "true")
				assert ("copy", obj.query (Xpath.custom_value #$ ["copy"]).as_string_8 ~ copy_value)
				assert ("custom count", obj.context_list ("condition/custom").count = dependencies.count + 2)
				across dependencies as dependency loop
					key := "depends_" + @ dependency.cursor_index.out
					assert (key, obj.query (Xpath.custom_value #$ [key]).as_string_8 ~ dependency)
				end
			else
				assert ("external object " + location, False)
			end
		end

	assert_parsed_xdoc (ecf_xdoc: EL_XML_DOC_CONTEXT)
		do
			assert_32 (ecf_xdoc.file_path.base + " parsed OK", not ecf_xdoc.parse_failed)
		end

	assert_valid_externals (
		pecf_path: FILE_PATH; variable_list: STRING; a_variable_count, a_eiffel_count, a_external_count: INTEGER
	)
		local
			ecf_xdoc: EL_XML_DOC_CONTEXT; eiffel_count, variable_count, external_count: INTEGER
			value, name, location, variable_reference: STRING
			variable_reference_set: EL_HASH_SET [STRING]
		do
			ecf_xdoc := new_ecf_xdoc (pecf_path)
			create variable_reference_set.make_equal (5)
			across variable_list.split (',') as var_name loop
				variable_reference_set.put (var_name)
			end
			across ecf_xdoc.context_list ("//variable[starts-with(@name, 'export_')]") as variable loop
				value := @ variable.node ["value"]
				lio.put_index_labeled_string (@ variable.cursor_index, Void, value)
				lio.put_new_line
				variable_count := variable_count + 1
				if value.starts_with ("$EIFFEL") then
					eiffel_count := eiffel_count + 1
				end
				name := @ variable.node ["name"]
				name.remove_head (Export_prefix.count)
				variable_reference := "$()"
				variable_reference.insert_string (name, 3)
				variable_reference_set.put (variable_reference)
			end
			assert ("variable count is " + a_variable_count.out, variable_count = a_variable_count)
			assert ("variables starting with $EIFFEL is " + a_eiffel_count.out, eiffel_count = a_eiffel_count)
			across << "external_include", "external_object" >> as element loop
				across ecf_xdoc.context_list ("//" + element) as l_external loop
					location := @ l_external.node ["location"]
					external_count := external_count + 1
					assert ("has some reference", across variable_reference_set as variable some location.has_substring (variable) end)
				end
			end
			assert ("external location count containing variable is " + a_external_count.out, external_count = a_external_count)
		end

	has_precompile (ecf_xdoc: EL_XML_DOC_CONTEXT; name: STRING): BOOLEAN
		do
			if attached ecf_xdoc.find_node ("/system/target/precompile[@name='precompile']") as precompile then
				Result := precompile ["location"].as_string_8.ends_with (name)
			end
		end

	library_count (ecf_xdoc: EL_XML_DOC_CONTEXT): INTEGER
		do
			Result := ecf_xdoc.context_list ("//library").count
		end

	new_ecf_xdoc (pecf_path: FILE_PATH): EL_XML_DOC_CONTEXT
		local
			converter: PYXIS_ECF_CONVERTER
		do
			create converter.make (eiffel_loop_dir + pecf_path, Work_area_dir + (pecf_path.base_name + ".xml"))
			converter.execute
			create Result.make_from_file (converter.output_path)
		end

feature {NONE} -- Constants

	Condition_count_table: EL_HASH_TABLE [INTEGER, STRING]
		once
			Result := <<
				["condition/platform/@value='windows'", 4],
				["condition/platform/@excluded_value='windows'", 2],
				["condition/dotnet/@value='false'", 2],
				["condition/concurrency/@excluded_value='none'", 2]
			>>
		end

	Export_prefix: STRING = "export_"

	Library_table: EL_HASH_TABLE [STRING, STRING]
		once
			Result := <<
				["EL_app_manage", "app-manage.ecf"],
				["EL_xml_scan", "xml-scan.ecf"],
				["base", "base.ecf"],
				["time", "time.ecf"]
			>>
		end

	Memory: EL_MEMORY
		once
			create Result
		end

	No_dependencies: ARRAY [STRING]
		once
			create Result.make_empty
		end

	Renaming_table: EL_HASH_TABLE [STRING, STRING]
		once
			Result := <<
				["JNI_ENVIRONMENT", "JAVA_ORB"],
				["SHARED_JNI_ENVIRONMENT", "JAVA_SHARED_ORB"]
			>>
		end

	Valid_platforms: EL_STRING_8_LIST
		once
			Result := "unix, windows"
		end

	Xpath: TUPLE [
		custom_value, external_include, external_object, library_location,
		named_option, renaming_new_name, setting: ZSTRING
	]
		once
			create Result
			Result.custom_value := "condition/custom [@name='%S']/@value"
			Result.external_include := "/system/target/external_include[condition/platform/@value='%S']"
			Result.external_object := "/system/target/external_object[%S]"
			Result.library_location := "/system/target/library[@name='%S']/@location"
			Result.named_option := "/system/target/option/%S[@name='%S']/@enabled"
			Result.renaming_new_name := "renaming[@old_name='%S']/@new_name"
			Result.setting := "/system/target/setting[@name='%S']/@value"
		end

end
