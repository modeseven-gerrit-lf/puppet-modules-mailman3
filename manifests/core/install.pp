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
class mailman3::core::install (
  $core_options,
  $core_version,
  $install_core,
) {
  validate_bool($install_core)
  validate_hash($core_options)
  validate_string($core_version)

  if ($install_core) {

    include mailman3::repo

    package { 'mailman3':
      ensure  => $core_version,
      require => Class['::mailman3::repo']
    }

    package { 'mailman3-hyperkitty':
      ensure  => present,
      require => Class['::mailman3::repo']
    }

    package { 'mailman3-selinux':
      ensure  => present,
      require => Class['::mailman3::repo']
    }

    if has_key($core_options, 'database') {

      validate_hash($core_options['database'])
      unless has_key($core_options['database'], 'class') {
        fail "Database options do not contain value for 'class'"
      }

      validate_string($core_options['database']['class'])

      if ($core_options['database']['class'] == 'mailman.database.postgresql.PostgreSQLDatabase') {
        package { 'python34-psycopg2':
          ensure  => present,
          require => Class['::mailman3::repo']
        }
      }
    }


  }

}

# vim: ts=2 sw=2 sts=2 et :
