# Cookbook:: cinc-server
# Provider:: config

include CincServer::Helpers

action :add do
  begin
    postgresql = new_resource.postgresql
    postgresql_memory = new_resource.postgresql_memory
    postgresql_vip = new_resource.postgresql_vip
    netsync = new_resource.netsync
    install_dir = node['cinc-server']['install_dir']

    # Keep cinc-server-ctl working on nodes where RVM exports its Ruby environment.
    # chef-server-ctl is kept as an alias because redborder-manager scripts still call it.
    %w(cinc-server-ctl chef-server-ctl).each do |ctl|
      cookbook_file "/usr/local/bin/#{ctl}" do
        source 'cinc-server-ctl-wrapper.sh'
        cookbook 'cinc-server'
        owner 'root'
        group 'root'
        mode '0755'
      end
    end

    link '/root/chef' do
      to '/var/chef'
      action ::File.directory?('/var/chef') ? :create : :delete
    end

    # Chef Server is still installed: the switch to Cinc is done by rb_migrate_to_cinc.sh, not here
    if ::File.directory?('/opt/opscode') && !::File.directory?(install_dir)
      Chef::Log.warn('Chef Server (/opt/opscode) is still installed. Run rb_migrate_to_cinc.sh to migrate to Cinc.')
    else
      role = chef_server_role

      if role == :primary
        # Installed, configured and started by rb_configure_leader.sh (systemd units opscode-*)
        node.default['cinc-server']['installed'] = true
        node.default['cinc-server']['datastore_configured'] = true
      elsif role == :secondary
        # Not the primary: erchef must not run here, whatever the chef-server service says. This
        # node is never installed, reconfigured nor started from here (a `reconfigure` creates
        # secrets of its own and starts the services under runit)
        running = chef_server_units.select { |unit| unit_active?(unit) }
        unless running.empty?
          Chef::Log.error("#{running.join(', ')} running in #{node.name}, which is not the chef-server primary " \
                          "(#{CincServer::Helpers::PRIMARY_MARK}). Only the primary must run erchef: " \
                          'stop and disable them')
        end

        chef_server_units.each do |unit|
          service unit do
            action :disable
            only_if { unit_enabled?(unit) && !unit_active?(unit) }
          end
        end
      end

      # Unlink the services of the runit tree that are down, so that runsvdir does not start them
      # again (after a reboot, for example) next to the systemd units. Running ones are left alone
      unless role == :unknown
        runit_services.each do |path, up|
          if up
            Chef::Log.warn("#{path} is running under runit, not unlinked")
            next
          end

          link path do
            action :delete
          end
        end
      end
    end

    # Change default permissions of crt file needed by webui (644)
    file "/root/.chef/trusted_certs/#{node['hostname']}.crt" do
      owner 'root'
      group 'root'
      mode '0644'
      action :touch
      only_if { ::File.exist?("/root/.chef/trusted_certs/#{node['hostname']}.crt") }
    end

    if postgresql
      # call to postgresql resource
      cinc_server_postgresql 'Postgresql configuration' do
        memory postgresql_memory
        chef_active false
        srmode 'master'
        netsync netsync
        virtual_ip postgresql_vip
        action :add
      end
    end

    Chef::Log.info('cinc-server cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    Chef::Log.info('cinc-server cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end
