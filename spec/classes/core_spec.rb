require 'spec_helper'

describe 'mailman3::core', :type => :class do

  context 'with defaults for all parameters' do
    it { is_expected.to contain_class('mailman3::core') }
    it { is_expected.to contain_class('mailman3::params') }
    it { is_expected.to contain_anchor('mailman3::core::begin') }
    it { is_expected.to contain_class('mailman3::core::install') }
    it { is_expected.to contain_class('mailman3::core::config') }
    it { is_expected.to contain_class('mailman3::core::service') }
    it { is_expected.to contain_anchor('mailman3::core::end') }
  end
end

# vim: ts=2 sw=2 sts=2 et :
