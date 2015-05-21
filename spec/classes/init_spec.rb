require 'spec_helper'
describe 'mailman3' do

  context 'with defaults for all parameters' do
    it { should contain_class('mailman3') }
  end
end
