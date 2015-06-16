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
class mailman3::db::postgres (
  $db_options,
  $db_tag,
  $manage_database,
) {
  validate_string($db_tag)
  validate_bool($manage_database)
  validate_hash($db_options)

  if ($manage_database) {

    validate_string($db_options['username'])
    validate_string($db_options['password'])
    validate_string($db_options['hostname'])
    validate_string($db_options['database'])

    $username = $db_options['username']
    $password = $db_options['password']
    $hostname = $db_options['hostname']
    $database = $db_options['database']

    # export postgresql database configuration

    @@postgresql::server::db { "$::{database}_$::{fdqn}":
      dbname   => $database,
      grant    => 'ALL',
      owner    => $username,
      password => $password,
      tag      => $db_tag,
      user     => $username,
    }
  }
}
