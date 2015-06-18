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
  $core_manage_database        = $mailman3::params::core_manage_database,
  $core_manage_firewall        = $mailman3::params::core_manage_firewall,
  $core_override_hyperkittycfg = {},
  $core_override_options       = {},
  $core_override_allowed_hosts = {},
  $core_refresh_service        = $mailman3::params::core_refresh_service,
  $core_service_enabled        = $mailman3::params::core_service_enabled,
  $core_version                = $mailman3::params::core_version,
  $db_tag                      = $mailman3::params::core_db_tag,
  $install_core                = $mailman3::params::install_core,
) inherits mailman3::params {

  # Make sure parameters are properly formatted
  validate_bool($install_core)
  validate_bool($core_manage_database)
  validate_bool($core_manage_firewall)
  validate_bool($core_refresh_service)
  validate_hash($core_override_hyperkittycfg)
  validate_hash($core_override_options)
  validate_hash($core_override_allowed_hosts)
  validate_string($db_tag)
  validate_string($core_version)

  unless is_bool($core_service_enabled) {
    validate_re($core_service_enabled, '^manual$',
    "${core_service_enabled} is not supported for service_enabled. \
Allowed values are true, false, 'manual'.")
  }

  # Merge together options with defaults from ::params, right most wins
  $core_hyperkittycfg = merge($mailman3::params::core_default_hyperkittycfg,
    $core_override_hyperkittycfg)

  $core_options = merge($mailman3::params::core_default_options,
    $core_override_options)

  $core_allowed_hosts = merge($mailman3::params::core_default_allowed_hosts,
    $core_override_allowed_hosts)

  anchor { 'mailman3::core::begin': }
  anchor { 'mailman3::core::end': }

  class { '::mailman3::core::install':
    core_options => $core_options,
    core_version => $core_version,
    install_core => $install_core,
  }

  class { '::mailman3::core::config':
    core_manage_database => $core_manage_database,
    core_manage_firewall => $core_manage_firewall,
    core_options         => $core_options,
    core_hyperkittycfg   => $core_hyperkittycfg,
    core_allowed_hosts   => $core_allowed_hosts,
    db_tag               => $db_tag,
  }

  class { '::mailman3::core::service':
    service_enabled => $core_service_enabled,
  }

  Anchor['mailman3::core::begin'] ->
    Class['mailman3::core::install'] ->
    Class['mailman3::core::config'] ->
    Class['mailman3::core::service'] ->
  Anchor['mailman3::core::end']

  # The config class should notify the service class when its resources change
  # We are doing it here because these classes don't have interdependencies and using
  # notify or subscribe within them would cause compile / tests to fail
  if ($core_refresh_service) {
    Class['mailman3::core::config'] ~> Class['mailman3::core::service']
  }

}
# vim: ts=2 sw=2 sts=2 et :
