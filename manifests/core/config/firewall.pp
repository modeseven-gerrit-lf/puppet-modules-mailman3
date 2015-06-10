# == Class: mailman3::core::config::firewall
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
class mailman3::core::config::firewall (
  $core_allowed_hosts,
  $core_manage_firewall,
  $core_options,
){
  validate_hash($core_allowed_hosts)
  validate_bool($core_manage_firewall)
  validate_hash($core_options)

  if ($core_manage_firewall) {
    if ( has_key($core_options, 'webservice') ) {

      if ( has_key($core_options['webservice'], 'hostname') ) {
        validate_string($core_options['webservice']['hostname'])
        $rest_hostname = $core_options['webservice']['hostname']
      }
      else {
        $rest_hostname = 'localhost'
      }

      if ( has_key($core_options['webservice'], 'port') ) {
        validate_string($core_options['webservice']['port'])
        $rest_port = $core_options['webservice']['port']
      }
      else {
        $rest_port = '8001'
      }

    }
    else {
      $rest_port     = '8001'
      $rest_hostname = 'localhost'
    }

    unless ($rest_hostname =~ '^localhost$|^127\.0\.0\.1$') {
      $core_allowed_hosts['rest'].each |String $host| {
        firewall { "060 mailman3 REST allow ${host}":
          proto  => 'tcp',
          state  => ['NEW'],
          action => 'accept',
          port   => $rest_port,
          source => $host,
        }
      }
    }

    if ( has_key($core_options, 'mta') ) {
      if (has_key($core_options['mta'], 'lmtp_host') ) {
        validate_string($core_options['mta']['lmtp_host'])
        $lmtp_host = $core_options['mta']['lmtp_host']
      }
      else {
        $lmtp_host = '127.0.0.1'
      }

      if (has_key($core_options['mta'], 'lmtp_port') ) {
        validate_string($core_options['mta']['lmtp_port'])
        $lmtp_port = $core_options['mta']['lmtp_port']
      }
      else {
        $lmtp_port = '8024'
      }
    }
    else {
      $lmtp_host = '127.0.0.1'
      $lmtp_port = '8024'
    }

    unless ($lmtp_host =~ '^localhost$|^127\.0\.0\.1$') {
      $core_allowed_hosts['lmtp'].each |String $host| {
        firewall { "060 mailman3 LMTP allow ${host}":
          proto  => 'tcp',
          state  => ['NEW'],
          action => 'accept',
          port   => $lmtp_port,
          source => $host,
        }
      }
    }
  }
}
