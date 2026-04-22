Vagrant.configure("2") do |config|                      #Specify the version of the object “config”;​

    os = "bento/rockylinux-9"
    host_net = "192.168.100"
    config.vm.synced_folder '.', '/vagrant', disabled: true
    ssh_public_key = File.read(File.expand_path("~/.ssh/id_ed25519.pub"))
	
	#Configurare FiiPractic-App
	#DE ADAUGAT OFF-FIREWALL + ENFORCE OFF	
	config.vm.define :app do |app_config|               #Define the VM object;​
        app_config.vm.provider "virtualbox" do |vb|     #Specify which provider should be used;​
            vb.memory = "2048"
            vb.cpus = 2                                 #Specify the properties of the VM;​
            vb.name = "FiiPractic-App"
            vb.gui = true
        end
        app_config.vm.host_name = 'app.fiipractic.lan'
        app_config.vm.box = "#{os}"
        app_config.vm.network "private_network", ip: "#{host_net}.10"
        app_config.vm.provision "shell", inline: <<-SHELL             #Optionally, we can add a provisioning step.​
            echo "root:fiipractic" | chpasswd
            echo "PasswordAuthentication yes" > /etc/ssh/sshd_config.d/99-vagrant.conf
            echo "PermitRootLogin yes" >> /etc/ssh/sshd_config.d/99-vagrant.conf
            echo "#{ssh_public_key}" >> ~/.ssh/authorized_keys
            timedatectl set-timezone Europe/Bucharest
            systemctl restart sshd
            yum install -y git
            yum install -y wget
            yum install -y vim
            yum update -y
        SHELL
    end
	
	#Configurare FiiPractic-GitLab
	
	config.vm.define :gitlab do |gitlab_config|
        gitlab_config.vm.provider "virtualbox" do |vb|     #Specify which provider should be used;​
            vb.memory = "4096"
            vb.cpus = 4                                 #Specify the properties of the VM;​
            vb.name = "FiiPractic-GitLab"
        end
        gitlab_config.vm.host_name = 'gitlab.fiipractic.lan'
        gitlab_config.vm.box = "#{os}"
        gitlab_config.vm.network "private_network", ip: "#{host_net}.20"
        gitlab_config.vm.disk :disk, size: "20GB", primary: true
        gitlab_config.vm.provision "shell", inline: <<-SHELL             #Optionally, we can add a provisioning step.​
            echo "root:fiipractic" | chpasswd
            echo "PasswordAuthentication yes" > /etc/ssh/sshd_config.d/99-vagrant.conf
            echo "PermitRootLogin yes" >> /etc/ssh/sshd_config.d/99-vagrant.conf
            echo "#{ssh_public_key}" >> ~/.ssh/authorized_keys
            timedatectl set-timezone Europe/Bucharest
            systemctl restart sshd
            yum install -y git
            yum install -y wget
            yum install -y vim
            yum update -y
        SHELL
	end
end
