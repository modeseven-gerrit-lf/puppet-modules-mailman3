require 'spec_helper'

describe 'mailman3::repo', :type => :class do

   it { is_expected.to contain_yumrepo('fedorapeople-mailman3') }

end
