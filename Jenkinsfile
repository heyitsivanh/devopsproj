pipeline {
  agent { label 'linux' }
  parameters {
    string(name: 'VM_HOST', defaultValue: '192.0.2.10', description: 'VM IP or DNS')
    string(name: 'VM_USER', defaultValue: 'ubuntu', description: 'VM SSH user')
  }
  stages {
    stage('Checkout') { steps { checkout scm } }
    stage('Deploy and execute') {
      steps {
        sshagent(credentials: ['vm-ssh-key']) {
          sh '''
            set -eu
            scp -o StrictHostKeyChecking=yes scripts/system_maintenance.sh "${VM_USER}@${VM_HOST}:/tmp/system_maintenance.sh"
            ssh -o StrictHostKeyChecking=yes "${VM_USER}@${VM_HOST}" 'chmod +x /tmp/system_maintenance.sh && sudo -n /tmp/system_maintenance.sh && sudo -n tail -n 20 /var/log/system_maintenance.log'
          '''
        }
      }
    }
  }
}
