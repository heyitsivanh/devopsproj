pipeline {
  agent { label 'linux-agent-01' }
  parameters {
    string(name: 'VM_HOST', defaultValue: '192.168.1.34', description: 'VM IP or DNS')
    string(name: 'VM_USER', defaultValue: 'jenkinsvm', description: 'VM SSH user')
  }
  stages {
    stage('Checkout') { steps { checkout scm } }
    stage('Deploy and execute') {
      steps {
        sshagent(credentials: ['linux-agent-ssh']) {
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
