# frozen_string_literal: true

#
# Cookbook:: grafana
# Resource:: plugin
#
# Copyright:: 2014, Jonathan Tron
# Copyright:: 2017, Andrei Skopenko
# Copyright:: 2021, Sous Chefs
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

unified_mode true
provides :grafana_plugin

property :plugin_name, String,
          name_property: true

property :grafana_cli_bin, String,
          default: '/usr/sbin/grafana-cli'

property :plugin_url, String

property :version, String
property :home_path, String, default: '/usr/share/grafana'
property :plugins_dir, String, default: '/var/lib/grafana/plugins'
property :owner, String, default: 'grafana'
property :group, String, default: 'grafana'

action_class do
  include Grafana::Cookbook::PluginHelper

  def install_plugin
    directory new_resource.plugins_dir do
      recursive true
      owner new_resource.owner
      group new_resource.group
      mode '0755'
    end

    name = new_resource.plugin_name
    installed = grafana_plugins_list_installed[name]
    return if installed && (!new_resource.version || installed == new_resource.version)

    converge_by("Installing plugin #{name}") do
      plugin_action(action: :install, name: name, plugin_url: new_resource.plugin_url, version: new_resource.version)
    end
  end
end

action :install do
  install_plugin
end

action :update do
  name = new_resource.plugin_name
  if new_resource.version || new_resource.plugin_url
    install_plugin
  else
    installed = grafana_plugins_list_installed[name]
    if installed.nil?
      install_plugin
    elsif plugin_update_available?(name, installed)
      converge_by("Updating plugin #{name}") do
        plugin_action(action: :update, name: name)
      end
    end
  end
end

action :remove do
  name = new_resource.plugin_name
  converge_by("Removing plugin #{name}") do
    plugin_action(action: :remove, name: name)
  end if grafana_plugins_list_installed.key?(name)
end
