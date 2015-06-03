require 'spec_helper'

describe 'mailman3::install', :type => :class do

  # default parameters from params.pp
  let(:params) {
    {
      'install_mailman'  => false,
      'mailman_version'  => 'installed',
      'options'          => {
        'mailman'        => {
          'user'         => 'mailman',
        },
      },
    }
  }

  # since we don't have default parameters in the class,
  # we should fail to compile if they're gone
  context 'with defaults for all parameters' do
    let (:params) {{}}

    it do
      expect {
        should compile
      }.to raise_error(RSpec::Expectations::ExpectationNotMetError,
        /Must pass /)
    end
  end

  # With good parameters
  context 'with known good parameters' do

    it { is_expected.to contain_yumrepo('fedorapeople-mailman3') }

    # it will need to look for user, but not right now
    #it { is_expected.to contain_user('mailman') }

    # shouldn't install any packages without explicit flags
    it do
      expect {
        should contain_package('mailman3')
      }.to raise_error(RSpec::Expectations::ExpectationNotMetError)
    end

    # should install if the flags are set

    it 'should have mailman if install_mailman is true' do
      params.merge!({'install_mailman' => true})

      should contain_package('mailman3').that_requires('Yumrepo[fedorapeople-mailman3]')
    end

  end

end
