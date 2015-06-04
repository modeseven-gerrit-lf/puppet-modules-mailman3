require 'spec_helper'

describe 'mailman3', :type => :class do

  context 'with defaults for all parameters' do
    it do
      expect {
        should compile
      }.to raise_error(RSpec::Expectations::ExpectationNotMetError,
        /This module's base class cannot be called directly./)
    end
  end
end

# vim: ts=2 sw=2 sts=2 et :
