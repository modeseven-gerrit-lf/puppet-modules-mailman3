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
class mailman3::web (
  $allowed_hosts          = $mailman3::params::web_allowed_hosts,
  $db_tag                 = $mailman3::params::web_db_tag,
  $django_settings_source = $mailman3::params::web_django_settings_source,
  $django_superuser_name  = $mailman3::params::web_django_superuser_name,
  $django_superadmin_pass = $mailman3::params::web_django_superadmin_pass,
  $django_version         = $mailman3::params::web_django_version,
  $hyperkitty_version     = $mailman3::params::web_hyperkitty_version,
  $install_web            = $mailman3::params::install_web,
  $manage_database        = $mailman3::params::web_manage_database,
  $manage_django_packages = $mailman3::params::web_manage_django_packages,
  $manage_django_settings = $mailman3::params::web_manage_django_settings,
  $manage_firewall        = $mailman3::params::web_manage_firewall,
  $manage_searchengine    = $mailman3::params::web_manage_searchengine,
  $override_options       = {},
  $postorius_version      = $mailman3::params::web_postorius_verions,
  $refresh_service        = $mailman3::params::web_refresh_service,
  $searchengine_tag       = $mailman3::params::web_searchengine_tag,
  $service_enabled        = $mailman3::params::web_service_enabled,
  $web_homedir            = $mailman3::params::web_homedir,
  $web_user               = $mailman3::params::web_user,
) inherits mailman3::params {

  # Make sure all of our params are properly formatted
  validate_array($allowed_hosts)
  validate_string($db_tag)
  validate_string($django_settings_source)
  validate_string($django_superuser_name)
  validate_string($django_superadmin_pass)
  validate_string($django_version)
  validate_string($hyperkitty_version)
  validate_bool($install_web)
  validate_bool($manage_database)
  validate_bool($manage_django_packages)
  validate_bool($manage_firewall)
  validate_bool($manage_searchengine)
  validate_string($postorius_version)
  validate_bool($refresh_service)
  validate_string($searchengine_tag)
  validate_bool($service_enabled)
  validate_absolute_path($web_homedir)
  validate_hash($override_options)
  validate_string($web_user)

  # Merge default options hash with hash from hiera
  $options = merge($mailman3::params::web_default_options, $override_options)

  anchor { 'mailman3::web::begin': }
  anchor { 'mailman3::web::end': }

  class { '::mailman3::web::install':
    django_settings_source => $django_settings_source,
    django_version         => $django_version,
    hyperkitty_version     => $hyperkitty_version,
    install_web            => $install_web,
    manage_django_packages => $manage_django_packages,
    manage_django_settings => $manage_django_settings,
    options                => $options,
    postorius_version      => $postorius_version,
    web_homedir            => $web_homedir,
    web_user               => $web_user,
  }

  Anchor['mailman3::web::begin'] ->
    Class['mailman3::web::install'] ->
  Anchor['mailman3::web::end']

}
