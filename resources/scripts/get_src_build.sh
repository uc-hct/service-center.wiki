#!/bin/bash


RED='\e[31;1m'
GREEN='\e[32;1m'
YELLOW='\e[33;1m'
BLUE='\e[34;1m'
MAGENTA='\e[35;1m'
CYAN='\e[36;1m'
WHITE='\e[37;1m'
ENDCOLOR='\e[0m'

HISTFILE=~/.bash_history
set -o history  # enable history

WORKDIR=`pwd`
BUILDROOT="$WORKDIR/resources"
CSE_PRODUCT_STRING="Building sccipt for Huawei CSE OpenSource version"

#ETCD Configurations
ETCD_VER=v3.2.9
#v3.2.1
#ETCD_ROOT_DOWNLOAD_URL=https://github.com/coreos/etcd/releases/download
ETCD_ROOT_DOWNLOAD_URL=https://storage.googleapis.com/etcd
ETCD_DOWNLOAD_URL="$ETCD_ROOT_DOWNLOAD_URL/$ETCD_VER/etcd-$ETCD_VER-linux-amd64.tar.gz"
ETCD_DESTINATION_FOLDER="$BUILDROOT/etcd-$ETCD_VER"

#Service Center configuration
CSE_CENTER_GITUB_URL=https://github.com/ServiceComb/service-center.git
CSE_CENTER_DESTINATION_FOLDER="$BUILDROOT/service-center"

# Goloang Configuration
GO_DOWNLOAD_ROOT_URL=https://storage.googleapis.com/golang
GO_DESTINATION_FOLDER="$BUILDROOT/go"
GO_VERSION="1.9.1"
GO_DOWNLOAD_URL=$GO_DOWNLOAD_ROOT_URL/go$GO_VERSION.linux-amd64.tar.gz



if [ $SUDO_USER ]; then CURRENT_USER=$SUDO_USER; else CURRENT_USER=`whoami`; fi

# Functions ==============================================

# return 1 if global command line program installed, else 0
# example
# echo "node: $(program_is_installed node)"
function program_is_installed {
  # set to 1 initially
  local return_=1
  # set to 0 if not found
  type $1 >/dev/null 2>&1 || { local return_=0; }
  # return value
  echo "$return_"
}

# return 1 if local npm package is installed at ./node_modules, else 0
# example
# echo "gruntacular : $(npm_package_is_installed gruntacular)"
function npm_package_is_installed {
  # set to 1 initially
  local return_=1
  # set to 0 if not found
  ls node_modules | grep $1 >/dev/null 2>&1 || { local return_=0; }
  # return value
  echo "$return_"
}

# display a message in red with a cross by it
# example
# echo echo_fail "No"
function echo_fail {
  # echo first argument in red
  printf "\e[31m✘ ${1}"
  # reset colours back to normal
  echo -e "\033[0m"
}

# display a message in green with a tick by it
# example
# echo echo_fail "Yes"
function echo_pass {
  # echo first argument in green
  printf "\e[32m✔ ${1}"
  # reset colours back to normal
  echo -e "\033[0m"
}

# echo pass or fail
# example
# echo echo_if 1 "Passed"
# echo echo_if 0 "Failed"
function echo_if {
  if [ $1 == 1 ]; then
    echo_pass $2
  else
    echo_fail $2
  fi
}

function download_service_center() {
  echo
  if [ ! -e $CSE_CENTER_DESTINATION_FOLDER ]
    then
    echo "Cloning Service Center..Please wait"
    git clone $CSE_CENTER_GITUB_URL $GOPATH/src/github.com/ServiceComb/service-center
    if [ $? -eq 0 ]
    then
      echo -e "$GREEN Cloning done..$ENDCOLOR"
    else
      echo -e "$RED!!!Error Cloning code!!!$ENDCOLOR"
    fi
  else
    echo "Service Center already cloned"
  fi
}

function build_service_center_with_go() {
  echo "building service center"
 # go get github.com/coreos/etcd
  #go get -u github.com/coreos/etcd/cmd/etcd
  #go get -u github.com/grpc-ecosystem/grpc-gateway/protoc-gen-grpc-gateway
  #go get -u github.com/grpc-ecosystem/grpc-gateway/protoc-gen-swagger
  #go get github.com/ServiceComb/service-center
  #cd $GOPATH/src/github.com/ServiceComb/service-center
  #go build
  cd $GOPATH/src/github.com/ServiceComb/service-center
  go get github.com/FiloSottile/gvt
  gvt restore

  chown -R $CURRENT_USER: $WORKDIR/resources
}



function build_service_center() {
  echo -e "$GREEN fetching go dependencies for service center $ENDCOLOR"
  #go get github.com/ServiceComb/service-center
  cd $GOPATH/src/github.com/ServiceComb/service-center
  go get github.com/FiloSottile/gvt
  gvt restore
  echo -e "$GREEN building service center $ENDCOLOR"
  go build -o service-center
  chown -R $CURRENT_USER: $WORKDIR/resources
}



function install_etcd() {
  #install etcd(version: 3.x) as a database service if it does not exist
  echo
  echo "Downloading etcd tar to local folder:  ${BUILDROOT}"
  echo "etcd URL: ${ETCD_DOWNLOAD_URL}"
  curl -L ${ETCD_DOWNLOAD_URL} -o "$ETCD_DESTINATION_FOLDER-linux-amd64.tar.gz"
  if [ -e $ETCD_DESTINATION_FOLDER ]; then
    echo "deleting old etcd folder: $ETCD_DESTINATION_FOLDER"
    rm -rf $ETCD_DESTINATION_FOLDER
  fi
  mkdir $ETCD_DESTINATION_FOLDER
  tar xzvf $ETCD_DESTINATION_FOLDER-linux-amd64.tar.gz -C $ETCD_DESTINATION_FOLDER --strip-components=1
}


function install_etcd_with_go() {
  #install etcd(version: 3.x) as a database service if it does not exist
  echo
  echo "Downloading etcd tar to local folder:  ${BUILDROOT}"
  echo "etcd URL: ${ETCD_DOWNLOAD_URL}"
  curl -L ${ETCD_DOWNLOAD_URL} -o "$ETCD_DESTINATION_FOLDER-linux-amd64.tar.gz"
  if [ -e $ETCD_DESTINATION_FOLDER ]; then
    echo "deleting old etcd folder: $ETCD_DESTINATION_FOLDER"
    rm -rf $ETCD_DESTINATION_FOLDER
  fi
  mkdir $ETCD_DESTINATION_FOLDER
  tar xzvf $ETCD_DESTINATION_FOLDER-linux-amd64.tar.gz -C $ETCD_DESTINATION_FOLDER --strip-components=1
}

function run_etcd() {
  echo
  echo "running etcd service"
  cd $ETCD_DESTINATION_FOLDER
  nohup ./etcd > log_etcd_.out 2>&1 &
}

check_program() {
for cmd in "$@"
do
	which ${cmd} > /dev/null 2>&1
	if [ $? -ne 0 ]
	then
		echo
		echo -e "$RED Cannot find command \"${cmd}\" $ENDCOLOR"
		echo
    install_${cmd}
		#exit 1
	fi
done
}

function install_go() {
  if [ -e $GO_DESTINATION_FOLDER ]; then
    echo "golang folder already exists: $GO_DESTINATION_FOLDER"
    source /etc/profile
  else
  	echo "Downloading goloang........$wget_go_cmd"
  	wget_go_cmd="$GO_DOWNLOAD_URL -O $GO_DESTINATION_FOLDER-linux-amd64.tar.gz"
  	wget ${wget_go_cmd}
  	if [ $? -eq 0 ]
    then
      echo -e "$GREEN successful download ..\"${wget_go_cmd}\" $ENDCOLOR"
      echo "Extracting ... please wait"
      mkdir $GO_DESTINATION_FOLDER
      tar xzvf $GO_DESTINATION_FOLDER-linux-amd64.tar.gz -C $GO_DESTINATION_FOLDER --strip-components=1
      if [ -z "${GOPATH}" ]
      then
      	echo "setting Go paths variables....."
      	touch "/etc/profile.d/golang.sh"
				{
				    echo '# GoLang'
				    echo "export GOROOT=$GO_DESTINATION_FOLDER"
				    echo "export PATH=\$PATH:$GO_DESTINATION_FOLDER/bin"
				    echo "export GOPATH=$GO_DESTINATION_FOLDER/work"
            echo "export PATH=\$PATH:\$GOPATH/bin"
				} | sudo tee -a /etc/profile.d/golang.sh > /dev/null
		    chmod +x "/etc/profile.d/golang.sh"
		    mkdir -p $GO_DESTINATION_FOLDER/{src,pkg,bin}
		    source /etc/profile
        /etc/profile.d/golang.sh
    		echo -e "$GREEN successful installed go ..\"$(go version)\" $ENDCOLOR"
      fi
    else
      echo -e "$RED!!!Error Downloading golang code .. !!!$ENDCOLOR"
  	fi
  fi
}



# ============================================== Functions

#Main Script starts here
echo
echo -e "$CYAN Product                   : $CSE_PRODUCT_STRING $ENDCOLOR"
echo -n "Checking necessary program for installation......"
echo

#
#
echo "node          $(echo_if $(program_is_installed etcd))"

if [ -e $BUILDROOT ]
then
  cd $BUILDROOT
else
  mkdir $BUILDROOT
  cd $BUILDROOT
fi

#Note: Check necessary program for installation
check_program tar git go etcd

#1 Download service center code
download_service_center

#2 run etcd
run_etcd

#3 build service center from Go
build_service_center

#_with_go
