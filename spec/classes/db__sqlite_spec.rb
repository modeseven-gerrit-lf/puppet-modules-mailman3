require 'spec_helper'

describe 'mailman3::db::sqlite', :type => :class do

  # known good parameters
  let(:params) {
    {
      'manage_database' => true,
      'db_path'         => '/path/to/database.db',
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
    it { is_expected.to contain_class('mailman3::db::sqlite') }

    # when TODO for this class is complete it will need to test for a file resource
    #it { is_expected.to contain_file('sqlite_dir') }
  end

  context 'with management flag set to false' do
    let(:params) {
      {
        'manage_database' => false,
        'db_path'         => '/path/to/database.db',
      }
    }

    it { is_expected.to contain_class('mailman3::db::sqlite') }

    # when TODO for this class is complete it wil need to test that a file resource is not present.
    #it { is_expected.to_not contain_file('sqlite_dir') }
  end
end


