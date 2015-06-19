require 'spec_helper'

describe 'mailman3::web', :type => :class do
  # uwsgi class freaks out on my machine unless we overwrite facts.

  # We're pretending to be Debian to avoid rspec failures from epel module,
  # which is a dependency of the python module we're using.
  let(:facts) { {
    :fdqn            => 'my.test.com',
    :ipaddress       => '10.0.0.42',
    :osfamily        => 'Debian',
    :operatingsystem => '8.0',
  } }

  context 'with defaults for all parameters' do
    it { is_expected.to contain_class('mailman3::web') }
    it { is_expected.to contain_class('mailman3::params') }
    it { is_expected.to contain_anchor('mailman3::web::begin') }
    it { is_expected.to contain_class('mailman3::web::install') }
    #it { is_expected.to contain_class('mailman3::web::config') }
    #it { is_expected.to contain_class('mailman3::web::service') }
    it { is_expected.to contain_anchor('mailman3::web::end') }
  end
end

# vim: ts=2 sw=2 sts=2 et :
