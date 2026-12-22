# frozen_string_literal: true

# Cookbook:: grafana
# Resource:: config_auth_okta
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

unified_mode true
provides :grafana_config_auth_okta
provides :grafana_config_auth_otka

use 'partial/_config_file'

property :name, String,
          default: 'Okta'

property :enabled, [true, false],
          default: false

property :allow_sign_up, [true, false]

property :client_id, String

property :client_secret, String

property :scopes, [String, Array],
          default: 'openid profile email groups',
          coerce: proc { |p| Array(p).join(' ') }

property :auth_url, String

property :token_url, String

property :api_url, String

property :allowed_domains, [String, Array],
          coerce: proc { |p| Array(p).join(', ') }

property :allowed_groups, [String, Array],
          coerce: proc { |p| Array(p).join(', ') }

alias_method :allowed_group, :allowed_groups

def resource_config_path_override
  %w(auth.okta)
end

property :hosted_domain, String

property :role_attribute_path, String
