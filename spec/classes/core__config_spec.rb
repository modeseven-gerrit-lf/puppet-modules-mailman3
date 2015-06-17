require 'spec_helper'

describe 'mailman3::core::config', :type => :class do

  # since we have no default parameters defined,
  # we should fail if nothing is passed
  context 'with defaults for all parameters' do
    let (:params) {{}}
    it { is_expected.to_not compile }
  end

  # assumed default parameters from params.pp
  context 'with assumed default parameters' do
    let (:params) {
      {
        'db_tag'               => 'testtag',
        'core_allowed_hosts'   => {
          'rest'               => ['0.0.0.0'],
          'lmtp'               => ['0.0.0.0'],
        },
        'core_hyperkittycfg'   => {
          'general'            => {
            'base_url'         => 'http://localhost:8000/archives',
            'api_key'          => 'SecretArchiverAPIKey',
          },
        },
        'core_manage_database' => false,
        'core_manage_firewall' => true,
        'core_options'              => {
          'mailman'            => {
            'site_owner'       => 'root@localhost',
            'layout'           => 'fhs',
          },
          'paths.fhs'          => {
            'bin_dir'          => '/usr/libexec/mailman3',
            'var_dir'          => '/var/lib/mailman3',
            'queue_dir'        => '/var/spool/mailman3',
            'log_dir'          => '/var/log/mailman3',
            'lock_dir'         => '/run/lock/mailman3',
            'ext_dir'          => '/etc/mailman3.d',
            'pid_file'         => '/run/mailman3/master.pid',
          },
          'webservice'         => {
            'admin_user'       => 'restadmin',
            'admin_pass'       => 'GENERATE',
          },
        },
      } }

    it { is_expected.to contain_file('/etc/mailman.cfg').with(
      'ensure'  => 'file',
      'owner'   => 'mailman',
      'group'   => 'mailman',
      'mode'    => '0640',
      'content' => "; MANAGED BY PUPPET\n\n[mailman]\n  layout = fhs\n  site_owner = root@localhost\n\n[paths.fhs]\n  bin_dir = /usr/libexec/mailman3\n  ext_dir = /etc/mailman3.d\n  lock_dir = /run/lock/mailman3\n  log_dir = /var/log/mailman3\n  pid_file = /run/mailman3/master.pid\n  queue_dir = /var/spool/mailman3\n  var_dir = /var/lib/mailman3\n\n[webservice]\n  admin_pass = GENERATE\n  admin_user = restadmin\n\n",
    ) }

    it { is_expected.to contain_file('/etc/mailman3.d/hyperkitty.cfg').with(
      'ensure'  => 'file',
      'owner'   => 'mailman',
      'group'   => 'mailman',
      'mode'    => '0640',
      'content' => "; MANAGED BY PUPPET\n\n[general]\napi_key: SecretArchiverAPIKey\nbase_url: http://localhost:8000/archives\n\n"
    ) }

    it { is_expected.to contain_class('mailman3::core::config::firewall').with(
      'core_allowed_hosts' => {
        'rest'             => ['0.0.0.0'],
        'lmtp'             => ['0.0.0.0'],
      },
    ) }

  end

  context 'with user defined parameters' do
    let (:params) {
      {
        'db_tag'               => 'testtag',
        'core_allowed_hosts'   => {
          'rest'               => ['10.0.0.1'],
          'lmtp'               => ['10.0.0.1'],
        },
        'core_hyperkittycfg'   => {
          'general'            => {
            'base_url'         => 'http://example.com/archives',
            'api_key'          => 'superdifferentpassword',
          },
        },
        'core_manage_database' => false,
        'core_manage_firewall' => true,
        'core_options'              => {
          'mailman'            => {
            'site_owner'       => 'admin@example.com',
            'layout'           => 'fhs',
          },
          'paths.fhs'          => {
            'bin_dir'          => '/foo/libexec/mailman3',
            'var_dir'          => '/foo/lib/mailman3',
            'queue_dir'        => '/foo/spool/mailman3',
            'log_dir'          => '/foo/log/mailman3',
            'lock_dir'         => '/foo/lock/mailman3',
            'ext_dir'          => '/foo/mailman3.d',
            'pid_file'         => '/foo/mailman3/master.pid',
          },
          'webservice'         => {
            'admin_user'       => 'fooadmin',
            'admin_pass'       => 'bar',
          },
          'testsection'        => {
            'test_value'       => 'foobar',
          },
        },
      } }

    it { is_expected.to contain_file('/etc/mailman.cfg').with(
      'ensure'  => 'file',
      'owner'   => 'mailman',
      'group'   => 'mailman',
      'mode'    => '0640',
      'content' => "; MANAGED BY PUPPET\n\n[mailman]\n  layout = fhs\n  site_owner = admin@example.com\n\n[paths.fhs]\n  bin_dir = /foo/libexec/mailman3\n  ext_dir = /foo/mailman3.d\n  lock_dir = /foo/lock/mailman3\n  log_dir = /foo/log/mailman3\n  pid_file = /foo/mailman3/master.pid\n  queue_dir = /foo/spool/mailman3\n  var_dir = /foo/lib/mailman3\n\n[testsection]\n  test_value = foobar\n\n[webservice]\n  admin_pass = bar\n  admin_user = fooadmin\n\n",
    ) }

    it { is_expected.to contain_file('/etc/mailman3.d/hyperkitty.cfg').with(
      'ensure'  => 'file',
      'owner'   => 'mailman',
      'group'   => 'mailman',
      'mode'    => '0640',
      'content' => "; MANAGED BY PUPPET\n\n[general]\napi_key: superdifferentpassword\nbase_url: http://example.com/archives\n\n"
    ) }

    it { is_expected.to contain_class('mailman3::core::config::firewall').with(
      'core_allowed_hosts' => { 'rest' => ['10.0.0.1'], 'lmtp' => ['10.0.0.1'] },
    ) }

  end

  context 'with manage_firewall flag set to false' do

    let (:params) {
      {
        'db_tag'               => 'testtag',
        'core_hyperkittycfg'   => {},
        'core_manage_database' => false,
        'core_manage_firewall' => false,
        'core_allowed_hosts'   => {},
        'core_options'         => {},
      } }

    it { is_expected.to_not contain_class('mailman3::core::config::firewall') }

  end

end
