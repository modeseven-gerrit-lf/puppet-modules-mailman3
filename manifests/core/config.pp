# == Class: mailman3::core::config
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
class mailman3::core::config (
  $core_allowed_hosts,
  $core_hyperkittycfg,
  $core_manage_database,
  $core_manage_firewall,
  $core_options,
  $db_tag,
) {
  validate_string($db_tag)
  validate_bool($core_manage_database)
  validate_bool($core_manage_firewall)
  validate_hash($core_hyperkittycfg)
  validate_hash($core_options)
  validate_hash($core_allowed_hosts)

  anchor{ 'mailman3::core::config::begin': }
  anchor{ 'mailman3::core::config::end': }

  # TODO: generate secure admin password for REST interface
  file { '/etc/mailman.cfg':
    ensure  => file,
    owner   => 'mailman',
    group   => 'mailman',
    mode    => '0640',
    content => template('mailman3/mailman.cfg.erb')
  }

  file { '/etc/mailman3.d/hyperkitty.cfg':
    ensure  => file,
    owner   => 'mailman',
    group   => 'mailman',
    mode    => '0640',
    content => template('mailman3/hyperkitty.cfg.erb')
  }

  if ($core_manage_firewall) {
    class { 'mailman3::core::config::firewall':
      core_manage_firewall => $core_manage_firewall,
      core_allowed_hosts   => $core_allowed_hosts,
      core_options         => $core_options,
    }
  }

  if ($core_manage_database) {
    class { 'mailman3::core::config::db':
      core_manage_database => $core_manage_database,
      core_options         => $core_options,
      db_tag               => $db_tag,
    }
  }

}
