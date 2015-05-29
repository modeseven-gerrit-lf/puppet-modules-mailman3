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
  $install_mailman        = false

  # Mailman Core values
  $mailman_version        = 'installed' # could also be 3.0.0
  $mailman_user           = 'mailman'

  # default options hash
  $default_options = {
    'mailman'   => {
      'user'    => $mailman3::params::mailman_user,
    },
  }

}
# vim: ts=2 sw=2 sts=2 et :
