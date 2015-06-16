# == Class: mailman3::core::config::db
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
class mailman3::core::config::db (
  $core_manage_database,
  $core_options,
  $db_tag,
) {
  validate_string($db_tag)
  validate_bool($core_manage_database)
  validate_hash($core_options)

  if has_key($core_options, 'database') {

    validate_hash($core_options['database'])

    # string manipulation to parse our options from SQLAlchemy URL
    unless has_key($core_options['database'], 'url') {
      fail 'Database hash has no url'
    }

    validate_re($core_options['database']['url'], '^*://*')

    $db_url_arr = split($core_options['database']['url'], '://')
    $db_type    = $db_url_arr[0]

    case $db_type {
     /^sqlite/:   {
                    $db_path = $db_url_arr[1]

                    class { 'mailman3::db::sqlite':
                      manage_database => $core_manage_database,
                      db_path         => $db_path
                    }
                  }

      /^mysql/:   {
                    fail 'MySQL is not officially supported by Mailman 3 at this time.'

                    #$db_options_arr  = split($db_url_arr[1], '[:@/]')

                    #$db_options = {
                      #'username' => $db_options_arr[0],
                      #'password' => $db_options_arr[1],
                      #'hostname' => $db_options_arr[2],
                      #'database' => $db_options_arr[3],
                    #}

                    #class { '::mailman3::db::mysql':
                      #db_tag          => $db_tag,
                      #manage_database => $core_manage_database,
                      #options         => $core_options,
                    #}
                    }
      /^postgres/:  {
                      $db_database_arr = split($db_url_arr[1], '/')
                      $db_options_arr  = split($db_url_arr[1], '[:@/]')

                      $db_options = {
                        'username' => $db_options_arr[0],
                        'password' => $db_options_arr[1],
                        'hostname' => $db_options_arr[2],
                        'database' => $db_options_arr[3],
                      }

                      class { 'mailman3::db::postgres':
                        db_tag          => $db_tag,
                        manage_database => $core_manage_database,
                        db_options      => $db_options,
                      }
                    }
      default:      { }
    }
  }
}
