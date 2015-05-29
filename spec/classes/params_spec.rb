require 'spec_helper'

describe 'mailman3::params' do
  context 'with defaults' do
    it { is_expected.to contain_class('mailman3::params')}
  end
end

# vim: ts=2 sw=2 sts=2 et :
