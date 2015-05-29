require 'spec_helper'

describe 'mailman3', :type => :class do

  context 'with defaults for all parameters' do
    it { is_expected.to contain_class('mailman3') }
    it { is_expected.to contain_class('mailman3::params') }
    it { is_expected.to contain_anchor('mailman3::begin') }
    it { is_expected.to contain_class('mailman3::install') }
    it { is_expected.to contain_anchor('mailman3::end') }
  end
end

# vim: ts=2 sw=2 sts=2 et :
