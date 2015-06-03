# == Class: mailman3
#
# Full description of class mailman3 here.
#
# === Parameters
#
# Document parameters here.
#
# [*sample_parameter*]
#   Explanation of what this parameter affects and what it defaults to.
#   e.g. "Specify one or more upstream ntp servers as an array."
#
# === Variables
#
# Here you should define a list of variables that this module would require.
#
# [*sample_variable*]
#   Explanation of how this variable affects the function of this class and if
#   it has a default. e.g. "The parameter enc_ntp_servers must be set by the
#   External Node Classifier as a comma separated list of hostnames." (Note,
#   global variables should be avoided in favor of class parameters as
#   of Puppet 2.6.)
#
# === Examples
#
#  class { 'mailman3':
#    servers => [ 'pool.ntp.org', 'ntp.local.company.com' ],
#  }
#
# === Authors
#
# Josh Farwell
#
# === Copyright
#
# Copyright 2015 Josh Farwell, unless otherwise noted.
#
class mailman3::install (
  $install_mailman,
  $mailman_version,
  $options
) {
  validate_bool($install_mailman)
  validate_string($mailman_version)
  validate_hash($options)

  # Install mailman3 yum repo - EL7 only at this time
  yumrepo { 'fedorapeople-mailman3':
    ensure   => present,
    name     => 'fedorapeople-mailman3',
    descr    => 'FedoraPeople Mailman 3 Repo',
    baseurl  => 'https://repos.fedorapeople.org/repos/abompard/hyperkitty/el-7/x86_64/',
    gpgcheck => 'no',
    enabled  => true,
  }

  # Install mailman core if we want to
  # TODO: Split out into subclasses for each application component
  if ($install_mailman) {
    package { 'mailman3':
      ensure  => $mailman_version,
      require => Yumrepo['fedorapeople-mailman3'],
    }

  }

}

# vim: ts=2 sw=2 sts=2 et :
