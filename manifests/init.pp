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
# Josh Farwell <jfarwell@linuxfoundation.org>
#
# === Copyright
#
# Copyright 2015 Josh Farwell, unless otherwise noted.
#
class mailman3 (
  $install_mailman          = $mailman3::params::install_mailman,
  $mailman_version          = $mailman3::params::version,
  $override_options         = {},
  $override_secure_options  = {},
) inherits mailman3::params {

  # Make sure parameters are properly formatted
  validate_bool($install_mailman)
  validate_string($mailman_version)
  validate_hash($override_options)
  validate_hash($override_secure_options)

  # Merge our default options hash with overrides, right wins over left
  $options = merge($mailman3::params::default_options, $override_options)

  $secure_options = merge($mailman3::params::default_secure_options,
    $override_secure_options)

  anchor { 'mailman3::begin': }
  anchor { 'mailman3::end': }

  class { '::mailman3::install':
    install_mailman   => $install_mailman,
    mailman_version   => $mailman_version,
    options           => $options,
  }

  Anchor['mailman3::begin'] ->
    Class['mailman3::install'] ->
  Anchor['mailman3::end']

}
# vim: ts=2 sw=2 sts=2 et :
