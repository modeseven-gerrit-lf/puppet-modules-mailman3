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
class mailman3::web::install (
  $django_version,
  $hyperkitty_version,
  $install_web,
  $manage_django_packages,
  $manage_webserver,
  $options,
  $postorius_version,
  $use_cas,
  $web_homedir,
  $web_user,
)  {
  validate_string($django_version)
  validate_string($hyperkitty_version)
  validate_bool($install_web)
  validate_bool($manage_django_packages)
  validate_bool($manage_webserver)
  validate_hash($options)
  validate_string($postorius_version)
  validate_bool($use_cas)
  validate_absolute_path($web_homedir)
  validate_string($web_user)

  # install web server if we are managing web server
  if ($manage_webserver) {
    include '::uwsgi'
  }

  # pulls path out of config data into variables we can use
  # if we don't have these keys defined, something is wrong
  if has_key($options, 'paths') {

    if has_key($options['paths'], 'var_dir') {
      validate_absolute_path($options['paths']['var_dir'])
      $web_vardir = $options['paths']['var_dir']
    }
    else {  fail "No valid var_dir in options['paths']" }

    if has_key($options['paths'], 'static_dir') {
      validate_absolute_path($options['paths']['static_dir'])
      $web_staticdir = $options['paths']['static_dir']
    }
    else {  fail "No valid static_dir in options['paths']" }

    if has_key($options['paths'], 'log_file') {
      validate_absolute_path($options['paths']['log_file'])
      $web_logfile = $options['paths']['log_file']
    }
    else {  fail "No valid log_file in options['paths']" }

  }
  else { fail "No valid 'paths' section in options hash" }


  if ($install_web) {

    # include python class for pip and virtualenv
    include ::python

    # create service user
    user { $web_user:
      ensure     => present,
      comment    => 'Mailman3 Web Service User',
      home       => $web_homedir,
      managehome => true,
      shell      => '/bin/bash',
      system     => true,
    }

    # create needed dirs and files from config data
    file { [
        $web_vardir,
        $web_staticdir,
        $web_homedir,
      ]:
      ensure  => directory,
      owner   => $web_user,
      group   => $web_user,
      require => User[$web_user],
    }

    file { $web_logfile:
      ensure  => file,
      owner   => $web_user,
      group   => $web_user,
      require => User[$web_user],
    }

    # install django production project files from mailman-bundler
    # we have two sets of files, one for CAS and one for not CAS.
    unless ($use_cas) {
      file { "${web_homedir}/djangoproject":
        ensure  => directory,
        owner   => $web_user,
        group   => $web_user,
        source  => 'puppet:///modules/mailman3/djangoproject',
        recurse => remote,
        require => User[$web_user],
      }
    }
    else {
      file { "${web_homedir}/djangoproject":
        ensure  => directory,
        owner   => $web_user,
        group   => $web_user,
        source  => 'puppet:///modules/mailman3/djangoproject_cas',
        recurse => remote,
        require => User[$web_user],
      }
    }

    # create virtualenv
    python::virtualenv { "${web_homedir}/virtualenv":
      ensure     => present,
      version    => 'system',
      systempkgs => true,
      owner      => $web_user,
      group      => $web_user,
      cwd        => "${web_homedir}/virtualenv",
      timeout    => 0,
      require    => [
                      User[$web_user],
                      Class['::python'],
                    ],
    }

    if ($manage_django_packages) {
      python::pip { 'Django':
        ensure     => $django_version,
        virtualenv => "${web_homedir}/virtualenv",
        before     => [
                        Python::Pip['postorius'],
                        Python::Pip['hyperkitty'],
                      ],
      }
    }
    else {
      warning "If Django has not already been installed in global site-packages, \
Pip will install it as a dependency automatically."
    }

    if ($use_cas) {
      python::pip { 'django-cas-client':
        ensure     => '1.2.0',
        virtualenv => "${web_homedir}/virtualenv",
      }
    }

    # install mailman3-web packages
    # pip resources autorequire their virtualenvs
    python::pip { 'postorius':
      ensure     => $postorius_version,
      virtualenv => "${web_homedir}/virtualenv",
    }

    python::pip { 'hyperkitty':
      ensure     => $hyperkitty_version,
      virtualenv => "${web_homedir}/virtualenv",
    }

    # TODO: should figure out based on options whether to install these deps
    python::pip { 'whoosh':
      ensure     => present,
      virtualenv => "${web_homedir}/virtualenv",
    }

    python::pip { 'beautifulsoup':
      ensure     => present,
      virtualenv => "${web_homedir}/virtualenv",
    }

    include mailman3::repo

    package { 'nodejs-less':
      ensure  => installed,
      require => Class['mailman3::repo'],
    }

  }

}
