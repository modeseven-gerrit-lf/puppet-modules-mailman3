require 'spec_helper'

describe 'mailman3::core::install', :type => :class do

  # default parameters from params.pp
  let(:params) {
    {
      'install_core'  => true,
      'core_version'  => 'installed',
      'core_options'  => {},
      }
    }

  # since we don't have default parameters in the class,
  # we should fail to compile if they're gone
  context 'with defaults for all parameters' do
    let (:params) {{}}
    it { is_expected.to_not compile }
  end

  # With good parameters, we should include repo install packages by default
  context 'with known good parameters' do
    it { is_expected.to contain_package('mailman3') }
    it { is_expected.to contain_package('mailman3-hyperkitty') }
    it { is_expected.to contain_package('mailman3-selinux') }
    it { is_expected.to contain_class('mailman3::repo') }
    it { is_expected.to contain_yumrepo('fedorapeople-mailman3') }
  end

  context 'with install flags disabled' do

    # should not install if the flags are set
    let(:params) {
      {
        'install_core'  => false,
        'core_version'  => 'installed',
        'core_options'  => {},
        }
      }

    it { is_expected.to_not contain_package('mailman3') }
    it { is_expected.to_not contain_package('mailman3-hyperkitty') }
    it { is_expected.to_not contain_package('mailman3-selinux') }
    it { is_expected.to_not contain_class('mailman3::repo') }
    it { is_expected.to_not contain_yumrepo('fedorapeople-mailman3') }

  end

  context 'with a PostGresSQL database class in config' do

    let(:params) {
      {
        'install_core'  => true,
        'core_version'  => 'installed',
        'core_options'  => {
          'database'    => {
            'class'     => 'mailman.database.postgresql.PostgreSQLDatabase',
          },
        },
      }
    }

    it { is_expected.to contain_package('python34-psycopg2') }
  end

  context 'with a non-Postgresql database in config' do

    let(:params) {
      {
        'install_core'  => true,
        'core_version'  => 'installed',
        'core_options'  => {
          'database'    => {
            'class'     => 'mailman.database.sqlite.FakeConfig',
          },
        },
      }
    }

    it { is_expected.to_not contain_package('python34-psycopg2') }
  end
end
