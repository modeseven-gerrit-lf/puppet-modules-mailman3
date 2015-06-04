# == Class: mailman3::core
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
# Josh Farwell <jfarwell@linuxfoundation.org>
#
# === Copyright
#
# Copyright 2015 Josh Farwell, unless otherwise noted.
#
class mailman3::core (
  $install_mailman = $mailman3::params::install_mailman,
  $mailman_version = $mailman3::params::version,
) inherits mailman3::params {

  # Make sure parameters are properly formatted
  validate_bool($install_mailman)
  validate_string($mailman_version)

  anchor { 'mailman3::core::begin': }
  anchor { 'mailman3::core::end': }

  class { '::mailman3::core::install':
    install_mailman => $install_mailman,
    mailman_version => $mailman_version,
  }

  #class { '::mailman3::core::config':
    #default_secure_options  => $mailman3::params::default_secure_options,
    #manage_database         => $manage_database,
    #manage_firewall         => $manage_firewall,
    #options                 => $options,
    #override_secure_options => $override_secure_options,
  #}

  Anchor['mailman3::core::begin'] ->
    Class['mailman3::core::install'] ->
    #Class['mailman3::core::config'] ->
  Anchor['mailman3::core::end']

}
# vim: ts=2 sw=2 sts=2 et :
