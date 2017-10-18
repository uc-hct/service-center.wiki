
[[_TOC_]]

# 1. Code Repositories

## 1.1 Project Descriptions

**PaaS repositories**

- [serviceComb-ServiceCenter](https://github.com/ServiceComb/service-center)
  - [service-center-Docs](https://github.com/ServiceComb/service-center/tree/master/docs)
- [ServiceComb-Java-Chassis](https://github.com/ServiceComb/ServiceComb-Java-Chassis)


**Champaign repositories**

- [ServiceCenter-Fork](https://github.com/ServiceComb/service-center)
  - [service-center-Docs](https://gitlab.com/cse-pact/service-center/wikis/home)
- [Java-Chassis-Fork](https://gitlab.com/cse-pact/ServiceComb-Java-Chassis)

## 1.2 Getting Started with Gitlab

**Using SSH Keys**

In order to start using ssh protocol with gitlab command line, follow the steps on [Gitlab Documentations](https://docs.gitlab.com/ce/ssh/README.html)

## 1.3 Forking Github Repos Into Gitlab

TODO: Describe brief steps
More Details: https://george.autonomic-networks.ele.tue.nl/fork-from-github-to-gitlab/

## 1.4 Uploading Slides to wiki

**Clone Wiki repo**

Using ssh:

```shell
git clone https://gitlab.com/cse-pact/service-center.wiki.git
```

Using https:

```shell
git clone git@gitlab.com:cse-pact/service-center.wiki.git
```

**Add slides**

1- create the new slides file inside the working directory
`$WORKING_DIRECTORY/resources/presentations`

2- Add the new slides to the list of the slides `$WORKING_DIRECTORY/presentations.md`.
Fill in the necessary metadata of the slides as necessary
(i.e., issue link, meeting date,..etc).

3- File name should be unix compatible (no white space). To browse the files seamlessly, please make sure to name the file in a relative way. For example, by the name of the feature, phase..etc

**Commit changes**

1- Add the changes to the repository

```shell
git add --all
```

2- Push changes

```shell
git commit -m "adding new slides"
git push
```

# 2. Building

## 2.1 A Script to Build for 1st Time

The [shell script](resources/scripts/get_src_build.sh), dubbed `get_src_build.sh`, executes all
the steps to build service center. The script is tested for Linux.

**To build service center execute the following steps:**

1- Download the [script](resources/scripts/get_src_build.sh) into a local folder (`workdir`).

2- Specify the relevant versions. For example:

```shell

#ETCD Configurations
ETCD_VER="v3.2.9"

# Goloang Configuration
GO_VERSION="1.9.1"
```

3- Specify the destination folder. By default the script creates a folder `resources` in
the current `workdir`.

4- Run the scripts as a `SUDO`

```shell
cd $workdir
sudo ./get_src_build.sh
```

5- The script will download golang and set the environments as follows:
- it install the prerequisities such as: `tar`, and `git`
- it creates a new file `/etc/profile.d/golang.sh` and updates `/etc/profile`
- it fetches all the required go dependencies
- it clones service-center from github.
- it builds the service-center.


6- to continue development in the same shell window, run the following command:

```shell
source /etc/profile.d/golang.sh
```

7- test your build:

```shell
go version
# go version go1.9.1 linux/amd64
echo $GOTPATH
# $workdir/resources/go/work
```
