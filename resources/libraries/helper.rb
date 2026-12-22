module CincServer
  module Helpers
    # Written by rb_configure_leader.sh in the manager that installs and configures cinc-server.
    # Only this node (the chef-server primary) runs erchef: every other manager with chef-server
    # enabled has its own cinc-server secrets and an empty local datastore and index, so an erchef
    # started there answers part of the cluster requests (erchef.service) with wrong data.
    PRIMARY_MARK = '/etc/redborder/chef-server-primary'.freeze

    def chef_server_units
      node['cinc-server']['services_list'].map { |srv| srv.start_with?('opscode-') ? srv : "opscode-#{srv}" }
    end

    def unit_active?(unit)
      system("systemctl is-active --quiet #{unit}")
    end

    def unit_enabled?(unit)
      `systemctl is-enabled #{unit} 2>/dev/null`.strip == 'enabled'
    end

    # Role of this node: :primary, :secondary or :unknown. Nothing in this check depends on the
    # chef server, its search or other nodes.
    # Installations made before the mark existed get it here, in the node running erchef. A node
    # without the mark and with erchef stopped is :unknown, not :secondary, if it shows that it is
    # or was a chef server (opscode-erchef enabled, or the admin key created by
    # `cinc-server-ctl user-create`): it can be the primary with erchef restarting, or an old
    # chef server. Nothing is changed in an :unknown node, someone has to decide
    def chef_server_role
      return :primary if ::File.exist?(PRIMARY_MARK)

      if unit_active?('opscode-erchef')
        ::File.write(PRIMARY_MARK, "#{node.name}\n")
        ::File.chmod(0o644, PRIMARY_MARK)
        Chef::Log.warn("#{PRIMARY_MARK} created: opscode-erchef is running in this node, " \
                       'so it is the chef-server primary')
        return :primary
      end

      admin_key = "#{node['cinc-server']['config_dir']}/admin.pem"
      hints = []
      hints << 'opscode-erchef is enabled' if unit_enabled?('opscode-erchef')
      hints << "#{admin_key} exists" if ::File.exist?(admin_key)
      return :secondary if hints.empty?

      Chef::Log.warn("chef-server role of #{node.name} unknown: no #{PRIMARY_MARK} and opscode-erchef is stopped, " \
                     "but #{hints.join(' and ')}. Nothing is changed: create the mark if this node is the " \
                     'chef-server primary, or stop and disable its opscode-* services if it is not')
      :unknown
    end

    # Services of the cinc-server runit tree that are still linked in services_dir: [[link, up?], ...]
    # They are left by `cinc-server-ctl reconfigure`; runsvdir starts every one of them again when it
    # starts (they are "normally up"), for example after a reboot
    def runit_services
      services_dir = node['cinc-server']['services_dir']
      return [] unless ::File.directory?(services_dir)

      sv = "#{node['cinc-server']['install_dir']}/embedded/bin/sv"
      ::Dir.glob("#{services_dir}/*").select { |path| ::File.symlink?(path) }.map do |path|
        status = ::File.executable?(sv) ? `#{sv} status #{path} 2>/dev/null` : ''
        [path, status.start_with?('run:')]
      end
    end

    def consul_service_registered?(service_id)
      system("curl -sf -o /dev/null http://localhost:8500/v1/agent/service/#{service_id}")
    end
  end
end
