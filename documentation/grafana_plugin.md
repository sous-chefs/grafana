# grafana_plugin

[back to resource list](https://github.com/sous-chefs/grafana#resources)

Manage Grafana plugins with the Grafana CLI.

## Actions

- `:install`
- `:update`
- `:remove`

## Properties

| Name                  | Type        |  Default                 | Description                                               | Allowed Values  |
| --------------------- | ----------- | ------------------------ | --------------------------------------------------------- | --------------- |
| `name`                | String      |                          | Name of the plugin.                                       |                 |
| `action`              | String      | `install`                | Valid actions are `install`, `update`, `remove`.          |                 |
| `grafana_cli_bin`     | String      | `/usr/sbin/grafana-cli`  | The path to the grafana cli binary                        |                 |
| `plugin_url`          | String      |                          | The url to the custom plugin location                     |                 |

### Installation settings

- `version` pins the plugin release for both install and update. An explicit pin can downgrade a plugin.
- `home_path` defaults to `/usr/share/grafana`.
- `plugins_dir` defaults to `/var/lib/grafana/plugins`. All CLI actions use this directory.
- `owner` and `group` manage the plugin directory and both default to `grafana`.

A custom `plugin_url` bypasses the public catalogue. To replace a previously installed archive, supply the version shipped by the new archive as well.

## Examples

```ruby
grafana_plugin 'grafana-clock-panel' do
  action :install
  grafana_cli_bin '/usr/sbin/grafana-cli'
end
```

```ruby
grafana_plugin 'yesoreyeram-boomtable-panel' do
  action :install
  plugin_url 'https://github.com/axelrtgs/yesoreyeram-boomtable-panel/archive/feature/sorting.zip'
end
```
