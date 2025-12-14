#
# **************************************************************
# *                                                            *
# * Author: sunbin (2026)                                      *
# * URL: https://github.com/ceph/ceph				   		   *
# *                                                            *
# * Copyright notice:                                          *
# * Free use of this C++ Makefile template is permitted under  *
# * the guidelines and in accordance with the the MIT License  *
# * http://www.opensource.org/licenses/MIT                     *
# *                                                            *
# **************************************************************
#

TOPDIR := $(shell /bin/pwd)
core_src_dir = $(TOPDIR)
build_dir = $(TOPDIR)/build
ceph_src_dir = $(core_src_dir)/ceph-18.2.7
ceph_dest_dir = $(build_dir)/SOURCES/ceph-18.2.7
boost_src_dir = $(TOPDIR)/boost
pmdk_src_dir = $(TOPDIR)/pmdk
liburing_src_dir = $(TOPDIR)/liburing
ceph = ceph-18.2.7

START_TIME := $(shell date +%s)

all:  build_ceph
	$(eval END_TIME := $(shell date +%s))
	@echo "Total compile time: $(shell echo "scale=2; ($(END_TIME) - $(START_TIME)) / 60" | bc) minutes."
  
build_ceph:
	@(if [ -d $(build_dir) ]; then rm -rf $(build_dir); fi)
	@(mkdir -p $(build_dir)/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS})
	@(if [ -d $(ceph_dest_dir) ]; then mkdir -p $(ceph_dest_dir); fi)

	@echo "---------- copy ceph files ----------"
	@cp -a $(ceph_src_dir) $(ceph_dest_dir)
	@cp -a $(boost_src_dir) $(ceph_dest_dir)/src
	@cp -a $(pmdk_src_dir) $(ceph_dest_dir)/src
	@cp -a $(liburing_src_dir) $(ceph_dest_dir)/src
	@(cd $(build_dir)/SOURCES; rm -rf $(ceph)/.git; tar zcvf $(ceph).tar.gz $(ceph); rm -rf $(ceph))

	@echo "---------- copy spec ----------"
	@(cp -af $(core_src_dir)/$(ceph)/ceph.spec $(build_dir)/SPECS/)

	@echo "---------- build ceph ----------"
	@(rpmbuild -ba --define="_topdir $(build_dir)" --define="_debuginfo_subpackages 0" $(build_dir)/SPECS/ceph.spec)

install:
	@cp $(build_dir)/RPMS/noarch/*.noarch.rpm $(build_dir)/RPMS/x86_64/
	@(cd $(build_dir)/RPMS/x86_64; rpm -vih *.rpm --force)
	@rm -rf $(build_dir)/RPMS/x86_64/*.el8.noarch.rpm

clean:
	-rm -rf $(build_dir)
