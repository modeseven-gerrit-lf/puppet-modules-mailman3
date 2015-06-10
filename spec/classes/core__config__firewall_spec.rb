require 'spec_helper'

describe 'mailman3::core::config::firewall', :type => :class do
  # we do not have default values so the class should fail to compile
  context 'with defaults for all parameters' do
    let (:params) {{}}

    it do
      expect {
        should compile
      }.to raise_error(RSpec::Expectations::ExpectationNotMetError,
        /Must pass /)
    end
  end

  context 'with assumed default parameters' do
    let (:params) { {
        'core_manage_firewall' => true,
        'core_options'         => {},
        'core_allowed_hosts'   => {
          'rest' => ['0.0.0.0'],
          'lmtp' => ['0.0.0.0'],
          },
    } }

    # because default settings allow localhost only, no firewall changes are needed
    it { is_expected.to_not contain_firewall('060 mailman3 REST allow 0.0.0.0') }
    it { is_expected.to_not contain_firewall('060 mailman3 LMTP allow 0.0.0.0') }

  end

  # even if relevant settings are present, if the flag is false, no rules should be created
  context 'with manage_firewall flag set to false' do
    let (:params) { {
        'core_manage_firewall' => false,
        'core_options'         => {
          'webservice'         => {
            'hostname'         => 'example.com',
            'port'             => '4242',
          },
          'mta'                => {
            'lmtp_host'        => '10.1.10.1',
            'lmtp_port'        => '9999',
          },
        },
        'core_allowed_hosts'   => {
          'rest' => ['0.0.0.0'],
          'lmtp' => ['0.0.0.0'],
          },
    } }

    it { is_expected.to_not contain_firewall('060 mailman3 REST allow 0.0.0.0') }
    it { is_expected.to_not contain_firewall('060 mailman3 LMTP allow 0.0.0.0') }

  end

  context 'with user defined hostname and port' do
    let (:params) { {
        'core_allowed_hosts'   => {
          'rest'  => ['0.0.0.0'],
          'lmtp'  => ['0.0.0.0'],
          },
        'core_manage_firewall' => true,
        'core_options'         => {
          'webservice'         => {
            'hostname'         => 'example.com',
            'port'             => '4242',
          },
          'mta'                => {
            'lmtp_host'        => '10.1.10.1',
            'lmtp_port'        => '9999',
          },
        },
    } }

    it { is_expected.to contain_firewall('060 mailman3 REST allow 0.0.0.0').with(
      'proto'  => 'tcp',
      'state'  => ['NEW'],
      'action' => 'accept',
      'port'   => '4242',
      'source' => '0.0.0.0',
    ) }

    it { is_expected.to contain_firewall('060 mailman3 LMTP allow 0.0.0.0').with(
      'proto'  => 'tcp',
      'state'  => ['NEW'],
      'action' => 'accept',
      'port'   => '9999',
      'source' => '0.0.0.0',
    ) }

  end

  context 'with user defined allowed_hosts' do
    let (:params) { {
        'core_allowed_hosts'   => {
          'rest'               => ['10.0.0.0/16','10.1.10.2','example.com'],
          'lmtp'               => ['10.0.0.0/16','10.1.10.2','example.com'],
        },
        'core_manage_firewall' => true,
        'core_options'         => {
          'webservice'         => {
            'hostname'         => 'mail.example.com',
          },
          'mta'                => {
            'lmtp_host'        => '192.168.1.1',
          },
        },
    } }

    it { is_expected.to contain_firewall("060 mailman3 REST allow 10.0.0.0/16").with(
      'proto' => 'tcp',
      'state' => ['NEW'],
      'action' => 'accept',
      'port'   => '8001',
      'source' => '10.0.0.0/16',
    ) }

    it { is_expected.to contain_firewall("060 mailman3 REST allow 10.1.10.2").with(
      'proto' => 'tcp',
      'state' => ['NEW'],
      'action' => 'accept',
      'port'   => '8001',
      'source' => '10.1.10.2',
    ) }

    it { is_expected.to contain_firewall("060 mailman3 REST allow example.com").with(
      'proto' => 'tcp',
      'state' => ['NEW'],
      'action' => 'accept',
      'port'   => '8001',
      'source' => 'example.com',
    ) }

    it { is_expected.to contain_firewall("060 mailman3 LMTP allow 10.0.0.0/16").with(
      'proto' => 'tcp',
      'state' => ['NEW'],
      'action' => 'accept',
      'port'   => '8024',
      'source' => '10.0.0.0/16',
    ) }

    it { is_expected.to contain_firewall("060 mailman3 LMTP allow 10.1.10.2").with(
      'proto' => 'tcp',
      'state' => ['NEW'],
      'action' => 'accept',
      'port'   => '8024',
      'source' => '10.1.10.2',
    ) }

    it { is_expected.to contain_firewall("060 mailman3 LMTP allow example.com").with(
      'proto' => 'tcp',
      'state' => ['NEW'],
      'action' => 'accept',
      'port'   => '8024',
      'source' => 'example.com',
    ) }
  end
end

