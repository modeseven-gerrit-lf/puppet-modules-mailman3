require 'spec_helper'

describe 'mailman3::web::install', :type => :class do
  let(:facts) { {
    :fdqn                      => 'my.test.com',
    :ipaddress                 => '10.0.0.42',
    :osfamily                  => 'RedHat',
    :operatingsystem           => 'RedHat',
    :operatingsystemrelease    => '7.0',
  } }

  # No default params, so we should fail with 'must pass' if empty
  context 'with defaults for all parameters' do
    let(:params) {{}}

    it do
      expect {
        should compile
      }.to raise_error(RSpec::Expectations::ExpectationNotMetError,
        /Must pass /)
    end
  end

  context 'with good defaults for all parameters' do

    let(:params) {
      {
        'django_version'         => '1.7',
        'django_settings_source' => 'puppet:///modules/mailman3/djangoproject',
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_settings' => true,
        'manage_django_packages' => true,
        'postorius_version'      => 'present',
        'web_homedir'            => '/opt/mailman3-web',
        'web_user'               => 'mailman3-web',
        'options' => {
          'paths' => {
            'var_dir'    => '/opt/mailman3-web/data',
            'static_dir' => '/opt/mailman3-web/static',
            'log_file'   => '/opt/mailman3-web/mailman3-web.log',
          },
        },
      }
    }

    it { is_expected.to contain_class('python') }
    it { is_expected.to contain_class('mailman3::repo') }

    it { is_expected.to contain_user('mailman3-web').with(
      'home' => '/opt/mailman3-web',
    ) }

    it { is_expected.to contain_file('/opt/mailman3-web/data').with(
      'owner'   => 'mailman3-web',
      'group'   => 'mailman3-web',
    ).that_requires('User[mailman3-web]') }

    it { is_expected.to contain_file('/opt/mailman3-web/static').with(
      'owner'   => 'mailman3-web',
      'group'   => 'mailman3-web',
    ).that_requires('User[mailman3-web]') }

    it { is_expected.to contain_file('/opt/mailman3-web/mailman3-web.log').with(
      'owner'   => 'mailman3-web',
      'group'   => 'mailman3-web',
    ).that_requires('User[mailman3-web]') }

    it { is_expected.to contain_file('/opt/mailman3-web/djangoproject').with(
      'owner'   => 'mailman3-web',
      'group'   => 'mailman3-web',
      'source'  => 'puppet:///modules/mailman3/djangoproject'
    ).that_requires('User[mailman3-web]') }

    it { is_expected.to contain_python__virtualenv('/opt/mailman3-web/virtualenv').with(
      'owner' => 'mailman3-web',
      'group' => 'mailman3-web',
      'cwd'   => '/opt/mailman3-web/virtualenv',
    ).that_requires([ 'User[mailman3-web]', 'Class[python]' ] ) }

    it { is_expected.to contain_python__pip('Django').with(
      'ensure' => '1.7',
      'virtualenv' => '/opt/mailman3-web/virtualenv',
    ) }

    it { is_expected.to contain_python__pip('postorius').with(
      'ensure' => 'present',
      'virtualenv' => '/opt/mailman3-web/virtualenv',
    ) }

    it { is_expected.to contain_python__pip('hyperkitty').with(
      'ensure' => 'present',
      'virtualenv' => '/opt/mailman3-web/virtualenv',
    ) }

    it { is_expected.to contain_python__pip('whoosh').with(
      'ensure' => 'present',
      'virtualenv' => '/opt/mailman3-web/virtualenv',
    ) }

    it { is_expected.to contain_python__pip('beautifulsoup').with(
      'ensure' => 'present',
      'virtualenv' => '/opt/mailman3-web/virtualenv',
    ) }

    it { is_expected.to contain_class('mailman3::repo') }

    it { is_expected.to contain_package('nodejs-less') }

  end

  context 'with install_web flag set to false' do

    let(:params) {
      {
        'django_version'         => '',
        'django_settings_source' => '',
        'hyperkitty_version'     => '',
        'install_web'            => false,
        'manage_django_settings' => false,
        'manage_django_packages' => true,
        'postorius_version'      => '',
        'web_homedir'            => '/',
        'web_user'               => 'test',
        'options' => {
          'paths' => {
            'var_dir'    => '/',
            'static_dir' => '/',
            'log_file'   => '/',
          },
        },
      }
    }

    it { is_expected.to_not contain_package('nodejs-less') }
    it { is_expected.to_not contain_class('mailman3::repo') }
    it { is_expected.to_not contain_class('python') }
    it { is_expected.to_not contain_user('test') }
    it { is_expected.to_not contain_file('/') }
    it { is_expected.to_not contain_file('//djangoproject') }
    it { is_expected.to_not contain_python__virtualenv('//virtualenv') }
    it { is_expected.to_not contain_python__pip('Django') }
    it { is_expected.to_not contain_python__pip('postorius') }
    it { is_expected.to_not contain_python__pip('hyperkitty') }
    it { is_expected.to_not contain_python__pip('whoosh') }
    it { is_expected.to_not contain_python__pip('beautifulsoup') }

  end

  context 'with manage flags set to false' do

    let(:params) {
      {
        'django_version'         => '1.7',
        'django_settings_source' => '',
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_packages' => false,
        'manage_django_settings' => false,
        'postorius_version'      => 'present',
        'web_homedir'            => '/opt/mailman3-web',
        'web_user'               => 'mailman3-web',
        'options' => {
          'paths' => {
            'var_dir'    => '/opt/mailman3-web/data',
            'static_dir' => '/opt/mailman3-web/static',
            'log_file'   => '/opt/mailman3-web/mailman3-web.log',
          },
        },
      }
    }

    it { is_expected.to_not contain_python__pip('Django') }
    it { is_expected.to_not contain_file('/opt/mailman3-web/djangoproject') }
    it { is_expected.to contain_python__pip('postorius') }

  end

  context 'with bad values for paths' do

    let(:params) {
      {
        'django_version'         => '1.7',
        'django_settings_source' => '',
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_settings' => false,
        'manage_django_packages' => false,
        'postorius_version'      => 'present',
        'web_homedir'            => '/opt/mailman3-web',
        'web_user'               => 'mailman3-web',
        'options' => {
          'paths' => {
            'var_dir'    => 'not a path',
            'static_dir' => 'not a path',
            'log_file'   => 'not a path',
          },
        },
      }
    }

    it do
      expect {
        should compile
      }.to raise_error(/"not a path" is not an absolute path. /)
    end
  end

  context 'with no keys in paths hash' do

    let(:params) {
      {
        'django_version'         => '1.7',
        'django_settings_source' => '',
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_settings' => false,
        'manage_django_packages' => false,
        'postorius_version'      => 'present',
        'web_homedir'            => '/opt/mailman3-web',
        'web_user'               => 'mailman3-web',
        'options'                => {
          'paths'                => {},
        },
      }
    }

    it do
      expect {
        should compile
      }.to raise_error(/No valid var_dir /)
    end
  end

  context 'with no keys in options hash' do

    let(:params) {
      {
        'django_version'         => '1.7',
        'django_settings_source' => '',
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_settings' => false,
        'manage_django_packages' => false,
        'postorius_version'      => 'present',
        'web_homedir'            => '/opt/mailman3-web',
        'web_user'               => 'mailman3-web',
        'options'                => {},
      }
    }

    it do
      expect {
        should compile
      }.to raise_error(/No valid 'paths' /)
    end
  end

end
