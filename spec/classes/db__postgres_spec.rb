require 'spec_helper'

describe 'mailman3::db::postgres', :type => :class do

  # known good parameters
  let(:params) {
    {
      'db_tag' => 'testtag',
      'manage_database' => true,
      'db_options' => {
        'username' => 'testuser',
        'password' => 'testpass',
        'hostname' => 'localhost',
        'database' => 'testdb',
      }
    }
  }

  context 'with defaults for all parameters' do
    let(:params) {{}}

    it do
      expect {
        should compile
      }.to raise_error(RSpec::Expectations::ExpectationNotMetError,
        /Must pass/)
    end
  end

  context 'with known good parameters' do
    it { is_expected.to contain_class('mailman3::db::postgres') }

    # we unfortunately can't test for exported resources.
    #it { is_expected.to contain_class('postgresql::server::db') }
  end
end


