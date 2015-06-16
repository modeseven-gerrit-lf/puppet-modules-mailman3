require 'spec_helper'

describe 'mailman3::core::config::db', :type => :class do

  # since we have no defaults params, should fail
  context 'with defaults for all parameters' do
    let (:params) {{}}

    it do
      expect {
        should compile
      }.to raise_error(RSpec::Expectations::ExpectationNotMetError,
        /Must pass /)
    end
  end


  # with defaults from params.pp
  context 'with assumed default parameters' do
    let (:params) { {
        'db_tag'               => 'mailman3-core',
        'core_manage_database' => true,
        'core_options'         => {},
    } }

    # defaults should do nothing because the application takes
    # care of it. This is the only class defined in the manifest.
    it { is_expected.to_not contain_class('mailman3::db::postgres') }
  end


  context 'with management flag set to false' do
    let (:params) {{
      'db_tag'               => '',
      'core_manage_database' => false,
      'core_options'         => {}
    }}

    it { is_expected.to_not contain_class('mailman3::db::postgres') }
  end


  context 'with a MySQL URL in options' do
    let (:params) {{
      'db_tag' => 'testtag',
      'core_manage_database' => true,
      'core_options'         => {
        'database'           => {
          'url'              => 'mysql://test:test@test/test',
        }
      }
    }}

    it do
      expect {
        should compile
      }.to raise_error(
        /MySQL is not officially supported/)
    end
  end


  context 'with a SQLite URL in options' do
    let (:params) {{
      'db_tag' => 'testtag',
      'core_manage_database' => true,
      'core_options'         => {
        'database'           => {
          'url'              => 'sqlite:///path/to/database.db',
        },
      },
    }}

    it { is_expected.to_not contain_class('mailman3::db::postgres') }
    it { is_expected.to contain_class('mailman3::db::sqlite').with(
      'manage_database' => true,
      'db_path'         => '/path/to/database.db',
    ) }

  end


  context 'with a PostgreSQL URL in options' do
    let (:params) { {
        'db_tag' => 'test',
        'core_manage_database' => true,
        'core_options'         => {
          'database'           => {
            'url'              => 'postgres://myuser:mypassword@mypghost/mailman',
          },
        },
    } }

    it { is_expected.to contain_class('mailman3::db::postgres').with(
      'db_tag' => 'test',
      'manage_database' => true,
      'db_options' => {
        'username' => 'myuser',
        'password' => 'mypassword',
        'hostname' => 'mypghost',
        'database' => 'mailman',
    }, ) }
  end

  context 'with a malformed database URL' do
    let (:params) { {
        'db_tag' => 'test',
        'core_manage_database' => true,
        'core_options'         => {
          'database'           => {
            'url'              => 'garbage string with garbage',
          },
        },
    } }

    it do
      expect {
        should compile
      }.to raise_error(/does not match /)
    end

  end

  context 'with a database hash but no url value' do
    let (:params) { {
        'db_tag' => 'test',
        'core_manage_database' => true,
        'core_options'         => {
          'database'           => {},
        },
    } }

    it do
      expect {
        should compile
      }.to raise_error(/Database hash has no url/)
    end
  end

end
