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

  # Mangement Booleans
  # Core
  $core_manage_database = true
  $core_manage_firewall = true
  $core_refresh_service = true
  $core_service_enabled = true
  $install_core         = true

  # Web
  $install_web                = true
  $web_manage_database        = true
  $web_manage_django_packages = true
  $web_manage_django_settings = true
  $web_manage_firewall        = true
  $web_manage_searchengine    = true
  $web_refresh_service        = true
  $web_service_enabled        = true

  # Shared values
  $hyperkitty_apikey  = 'SecretArchiverAPIKey'
  $hyperkitty_baseurl = 'http://localhost:8000/archives'
  $rest_admin_user    = 'restadmin'
  $rest_admin_pass    = 'restpass'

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

  # Web Default Values
  $web_allowed_hosts              = ['0.0.0.0']
  $web_db_tag                     = 'mailman3-web'
  $web_django_settings_source     = 'puppet:///modules/mailman3/djangoproject'
  $web_django_superadmin_username = 'mailmanadmin'
  $web_django_superadmin_pass     = 'changeme'
  $web_django_version             = '1.7'
  $web_hyperkitty_version         = 'present'
  $web_postorius_version          = 'present'
  $web_searchengine_tag           = 'mailman3-web'
  $web_user                       = 'mailman3-web'

  $web_homedir             = '/opt/mailman3-web'
  $web_logfile             = '/opt/mailman3-web/mailman3-web.log'
  $web_vardir              = '/opt/mailman3-web/data'
  $web_staticdir           = '/opt/mailman3-web/static'
  $web_security_key        = 'GENERATE'
  $web_browserid_audiences = [ 'http://localhost:8000', 'http://127.0.0.1:8000' ]
  $web_database_engine     = 'django.db.backends.sqlite3'
  $web_database_name       = "os.path.join(VAR_DIR, 'mailman-web.sqlite')"
  $web_haystack_engine     = 'haystack.backends.whoosh_backend.WhooshEngine'
  $web_haystack_path       = "os.path.join(VAR_DIR, 'fulltext_index')"

  # Mailman Core default options hashes
  $core_default_allowed_hosts = {
    'rest' => ['0.0.0.0'],
    'lmtp' => ['0.0.0.0'],
  }

  $core_default_hyperkittycfg = {
    'general'    => {
      'base_url' => $mailman3::params::hyperkitty_baseurl,
      'api_key'  => $mailman3::params::hyperkitty_apikey,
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

    'webservice'   => {
      'admin_user' => $mailman3::params::rest_admin_user,
      'admin_pass' => $mailman3::params::rest_admin_pass,
    }
  }

  # Web options hashes
  $web_default_options = {
    'paths'        => {
      'var_dir'    => $mailman3::params::web_vardir,
      'static_dir' => $mailman3::params::web_staticdir,
      'log_file'   => $mailman3::params::web_logfile,
    },
    'security_key'        => $mailman3::params::web_security_key,
    'browserid_audiences' => $mailman3::params::web_browserid_audiences,
    'databases'           => {
      'default'           => {
        'engine'          => $mailman3::params::web_database_engine,
        'name'            => $mailman3::params::web_database_name,
      },
    },
    'haystack_connections' => {
      'default'            => {
        'engine'           => $mailman3::params::web_haystack_engine,
        'path'             => $mailman3::params::web_haystack_path,
      },
    },
  }

}
# vim: ts=2 sw=2 sts=2 et :
