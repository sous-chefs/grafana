# frozen_string_literal: true

# Cookbook:: grafana
# Library:: plugin
#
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
#

module Grafana
  module Cookbook
    module PluginHelper
      private

      def plugin_update_available?(name, installed)
        available = grafana_plugins_list_remote[name]
        return false unless available

        Gem::Version.new(available) > Gem::Version.new(installed)
      rescue ArgumentError
        Chef::Log.warn("Cannot compare plugin #{name} versions #{installed} and #{available}")
        false
      end

      def plugin_action(action:, name: nil, plugin_url: nil, version: nil)
        args = [new_resource.grafana_cli_bin, '--homepath', new_resource.home_path, '--pluginsDir', new_resource.plugins_dir]
        args.push('--pluginUrl', plugin_url) if plugin_url
        args.push('plugins', action.to_s)
        args << name if name
        args << version if version
        command = Mixlib::ShellOut.new(*args)
        command.run_command
        command.error!
        command.stdout
      end

      def grafana_plugins_list_remote
        plugins = plugin_action(action: :'list-remote').split("\n").select { |i| i.include?('id:') }.map { |i| i.delete_prefix('id: ') }
        plugins.map! { |p| p.split('version:').map(&:strip) }
        Chef::Log.debug("Remote available plugins: #{plugins.to_h}")

        plugins.to_h
      end

      def grafana_plugins_list_installed
        plugins = plugin_action(action: :ls).split("\n").select { |i| i.include?('@') }
        plugins.map! { |p| p.split('@').map(&:strip) }
        Chef::Log.debug("Installed plugins: #{plugins.to_h}")

        plugins.to_h
      end
    end
  end
end
