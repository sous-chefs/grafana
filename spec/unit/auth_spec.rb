# frozen_string_literal: true

require 'spec_helper'

describe 'Grafana authentication configuration' do
  platform 'ubuntu'
  step_into :grafana_config, :grafana_config_auth_okta, :grafana_config_auth_otka, :grafana_config_auth_generic_oauth, :grafana_config_auth_gitlab

  context 'with documented resource names' do
    recipe do
      grafana_config 'config'
      grafana_config_auth_okta 'config' do
        allowed_groups %w(ops dev)
      end
      grafana_config_auth_generic_oauth 'config' do
        email_attribute_name 'mail'
        email_attribute_path 'profile.email'
      end
      grafana_config_auth_gitlab 'config' do
        allowed_groups 'developers'
      end
    end

    it 'renders the provider-specific settings' do
      expect(chef_run).to render_file('/etc/grafana/grafana.ini').with_content(/\[auth.okta\].*allowed_groups\s*=\s*ops, dev/m)
      expect(chef_run).to render_file('/etc/grafana/grafana.ini').with_content(/\[auth.generic_oauth\].*email_attribute_name\s*=\s*mail/m)
      expect(chef_run).to render_file('/etc/grafana/grafana.ini').with_content(/email_attribute_path\s*=\s*profile.email/)
      expect(chef_run).to render_file('/etc/grafana/grafana.ini').with_content(/\[auth.gitlab\].*allowed_groups\s*=\s*developers/m)
    end
  end

  context 'with the original spelling' do
    recipe do
      grafana_config 'config'
      grafana_config_auth_otka 'config' do
        allowed_group 'ops'
      end
    end

    it 'writes the correct Okta section and key' do
      expect(chef_run).to render_file('/etc/grafana/grafana.ini').with_content(/\[auth.okta\].*allowed_groups\s*=\s*ops/m)
      expect(chef_run).not_to render_file('/etc/grafana/grafana.ini').with_content(/\[auth.otka\]/)
    end
  end
end

%w(ubuntu centos).each do |os|
  describe "Grafana from existing repositories on #{os}" do
    platform os
    step_into :grafana_install

    recipe do
      grafana_install 'custom' do
        manage_repo false
        package 'grafana-enterprise'
        version '11.0.0'
      end
    end

    it 'installs the requested package without managing repositories' do
      expect(chef_run).to install_package('Grafana').with(package_name: ['grafana-enterprise'], version: '11.0.0')
      expect(chef_run).not_to install_package('apt-transport-https')
      expect(chef_run).not_to add_apt_repository('grafana')
      expect(chef_run).not_to create_yum_repository('grafana')
    end
  end
end
