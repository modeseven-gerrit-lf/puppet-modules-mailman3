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
class mailman3::params {

  # TODO: Strategy for organizing this manifest
  # TODO: Secure_default_options hash
  # Mangement Booleans
  $core_manage_database = true
  $core_manage_firewall = true
  $core_refresh_service = true
  $core_service_enabled = true
  $install_core         = true

  # Shared values
  $rest_admin_user = 'restadmin'
  $rest_admin_pass = 'restpass'

  # Mailman Core values
  $core_db_tag  = 'mailman3-core'
  $core_version = 'installed' # could also be 3.0.0

  $core_layout     = 'fhs'
  $core_bin_dir    = '/usr/libexec/mailman3'
  $core_var_dir    = '/var/lib/mailman3'
  $core_queue_dir  = '/var/spool/mailman3'
  $core_log_dir    = '/var/log/mailman3'
  $core_lock_dir   = '/run/lock/mailman3'
  $core_ext_dir    = '/etc/mailman3.d'
  $core_pid_file   = '/run/mailman3/master.pid'
  $core_site_owner = 'root@localhost'

  $core_hyperkitty_baseurl = 'http://localhost:8000/archives'
  $core_hyperkitty_apikey  = 'SecretArchiverAPIKey'

  # Mailman Core default options hashes
  $core_default_allowed_hosts = {
    'rest' => ['0.0.0.0'],
    'lmtp' => ['0.0.0.0'],
  }

  $core_default_hyperkittycfg = {
    'general'    => {
      'base_url' => $mailman3::params::core_hyperkitty_baseurl,
      'api_key'  => $mailman3::params::core_hyperkitty_apikey,
    }
  }

  $core_default_options = {
    'mailman'      => {
      'site_owner' => $mailman3::params::core_site_owner,
      'layout'     => $mailman3::params::core_layout,
    },

    'paths.fhs'   => {
      'bin_dir'   => $mailman3::params::core_bin_dir,
      'var_dir'   => $mailman3::params::core_var_dir,
      'queue_dir' => $mailman3::params::core_queue_dir,
      'log_dir'   => $mailman3::params::core_log_dir,
      'lock_dir'  => $mailman3::params::core_lock_dir,
      'ext_dir'   => $mailman3::params::core_ext_dir,
      'pid_file'  => $mailman3::params::core_pid_file,
    },

    'webservice'    => {
      'admin_user'  => $mailman3::params::rest_admin_user,
      'admin_pass'  => $mailman3::params::rest_admin_pass,
    }
  }

}
# vim: ts=2 sw=2 sts=2 et :
