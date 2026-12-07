#	author: "Finnian Reilly"
#	copyright: "Copyright (c) 2001-2026 Finnian Reilly"
#	contact: "finnian at eiffel hyphen loop dot com"
#	license: "MIT license (See: en.wikipedia.org/wiki/MIT_License)"
#	date: "7 Dec 2026"
#	revision: "0.1"


for name in libcurl4-gnutls-dev python3-lxml scons; do
	install_status="$(dpkg -s $name 2>/dev/null | grep -c "install ok")"
	if [[ $install_status -eq "0" ]]; then
		sudo apt-get install $name
	else
		echo "Checking for $name OK"
	fi
done

mkdir -p $ISE_PRECOMP/EL
cp precomp/console-application.ecf $ISE_PRECOMP/EL

# /usr put scripts into /usr/local/bin
# sudo pip install . --prefix=/usr

pushd .

for dir_path in C_library/cURL C_library/vtd2eiffel/ contrib/C/Expat; do
	cd $dir_path
	. build.sh
	. build.sh -c
done
	
popd

cd test

launch_estudio test.ecf


