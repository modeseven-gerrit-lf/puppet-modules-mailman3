require 'spec_helper'

describe 'mailman3::web::install', :type => :class do
  # uwsgi class freaks out on my machine unless we overwrite facts.
  # We're pretending to be Debian to avoid rspec errors originating from the
  # epel class, which is included by the python class we are including.
  let(:facts) { {
    :fdqn            => 'my.test.com',
    :ipaddress       => '10.0.0.42',
    :osfamily        => 'Debian',
    :operatingsystem => '8.0',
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
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_packages' => true,
        'manage_webserver'       => true,
        'postorius_version'      => 'present',
        'use_cas'                => true,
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

    it { is_expected.to contain_class('uwsgi') }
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
      'source'  => 'puppet:///modules/mailman3/djangoproject_cas'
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

    it { is_expected.to contain_python__pip('django-cas-client').with(
      'ensure' => '1.2.0',
      'virtualenv' => '/opt/mailman3-web/virtualenv',
    ) }

    it { is_expected.to contain_class('mailman3::repo') }

    it { is_expected.to contain_package('nodejs-less') }

  end

  context 'with use_cas set to false' do

    let(:params) {
      {
        'django_version'         => '1.7',
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_packages' => true,
        'manage_webserver'       => true,
        'postorius_version'      => 'present',
        'use_cas'                => false,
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

    it { is_expected.to contain_file('/opt/mailman3-web/djangoproject').with(
      'owner'   => 'mailman3-web',
      'group'   => 'mailman3-web',
      'source'  => 'puppet:///modules/mailman3/djangoproject'
    ).that_requires('User[mailman3-web]') }

    it { is_expected.to_not contain_file('/opt/mailman3-web/djangoproject').with(
      'owner'   => 'mailman3-web',
      'group'   => 'mailman3-web',
      'source'  => 'puppet:///modules/mailman3/djangoproject_cas'
    ).that_requires('User[mailman3-web]') }

    it { is_expected.to_not contain_python__pip('django-cas-client').with(
      'ensure' => '1.2.0',
      'virtualenv' => '/opt/mailman3-web/virtualenv',
    ) }
  end

  context 'with install_web flag set to false' do

    let(:params) {
      {
        'django_version'         => '',
        'hyperkitty_version'     => '',
        'install_web'            => false,
        'manage_django_packages' => true,
        'manage_webserver'       => true,
        'postorius_version'      => '',
        'use_cas'                => true,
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

    it { is_expected.to contain_class('uwsgi') }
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
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_packages' => false,
        'manage_webserver'       => false,
        'postorius_version'      => 'present',
        'use_cas'                => false,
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

    it { is_expected.to_not contain_class('uwsgi') }
    it { is_expected.to_not contain_python__pip('Django') }

    it { is_expected.to contain_python__pip('postorius') }

  end

  context 'with bad values for paths' do

    let(:params) {
      {
        'django_version'         => '1.7',
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_packages' => false,
        'manage_webserver'       => false,
        'postorius_version'      => 'present',
        'use_cas'                => false,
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
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_packages' => false,
        'manage_webserver'       => false,
        'postorius_version'      => 'present',
        'use_cas'                => false,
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
        'hyperkitty_version'     => 'present',
        'install_web'            => true,
        'manage_django_packages' => false,
        'manage_webserver'       => false,
        'postorius_version'      => 'present',
        'use_cas'                => false,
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
