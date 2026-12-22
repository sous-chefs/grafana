# frozen_string_literal: true

require 'spec_helper'

describe 'grafana_plugin' do
  platform 'ubuntu'
  step_into :grafana_plugin
  let(:calls) { [] }
  let(:installed) { 'panel @ 1.9.0' }
  let(:catalogue) { 'id: panel version: 1.10.0' }

  before do
    allow(Mixlib::ShellOut).to receive(:new).and_wrap_original do |original, *args, **opts|
      next original.call(*args, **opts) unless args.first == '/usr/sbin/grafana-cli'

      calls << args
      output = { 'ls' => installed, 'list-remote' => catalogue }.fetch(args.last, '')
      double(run_command: nil, error!: nil, stdout: output)
    end
  end

  context 'updating a catalogue plugin' do
    recipe { grafana_plugin('panel') { action :update } }

    it 'upgrades from 1.9 to 1.10' do
      chef_run
      expect(calls.last.last(3)).to eq(%w(plugins update panel))
    end

    context 'with no catalogue entry' do
      let(:catalogue) { 'id: other version: 2.0.0' }

      it 'leaves the local plugin installed' do
        chef_run
        expect(calls.map(&:last)).to eq(%w(ls list-remote))
      end
    end

    context 'with a newer installed version' do
      let(:installed) { 'panel @ 1.11.0' }

      it 'does not downgrade' do
        chef_run
        expect(calls.map(&:last)).to eq(%w(ls list-remote))
      end
    end
  end

  context 'with an explicit archive' do
    let(:installed) { '' }
    recipe do
      grafana_plugin 'panel' do
        plugin_url 'https://example.org/panel.zip'
        home_path '/opt/grafana home'
        plugins_dir '/srv/plugins'
        owner 'service'
        group 'ops'
      end
    end

    it 'uses custom paths for local lookup and installation without querying the catalogue' do
      expect(chef_run).to create_directory('/srv/plugins').with(owner: 'service', group: 'ops')
      prefix = ['/usr/sbin/grafana-cli', '--homepath', '/opt/grafana home', '--pluginsDir', '/srv/plugins']
      expect(calls).to eq([prefix + %w(plugins ls), prefix + %w(--pluginUrl https://example.org/panel.zip plugins install panel)])
    end
  end

  context 'with a version pin' do
    recipe { grafana_plugin('panel') { version '1.8.0' } }

    it 'installs the requested release on drift' do
      chef_run
      expect(calls.last.last(4)).to eq(%w(plugins install panel 1.8.0))
    end

    context 'when the version matches' do
      let(:installed) { 'panel @ 1.8.0' }

      it 'avoids reinstalling and contacting the catalogue' do
        chef_run
        expect(calls.map(&:last)).to eq(['ls'])
      end
    end
  end
end
