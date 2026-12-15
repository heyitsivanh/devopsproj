pipeline {
  agent { label 'linux'}
  options { timestamps(); disableConcurrentBuilds() }
  parameters {
    string(name: 'VM_HOST', defaultValue: '192.168.1.34', description: 'Linux VM IP reachable from Jenkins')
    string(name: 'VM_USER', defaultValue: 'jenkinsvm', description: 'Linux SSH account')
  }
  environment {
    SSH_CREDENTIALS_ID = 'linux-agent-ssh'
    REMOTE_SCRIPT = '/opt/maintenance/system_maintenance.sh'
  }
  stages {
    stage('Validate script') {
      steps {
        sh 'bash -n system_maintenance.sh'
      }
    }
    stage('Deploy to Linux VM') {
      steps {
        sshagent(credentials: [env.SSH_CREDENTIALS_ID]) {
          sh '''#!/bin/bash
set -euo pipefail
SSH_OPTS="-o BatchMode=yes -o StrictHostKeyChecking=yes"
ssh $SSH_OPTS "${VM_USER}@${VM_HOST}" 'sudo -n install -d -m 755 /opt/maintenance'
scp $SSH_OPTS system_maintenance.sh "${VM_USER}@${VM_HOST}:/tmp/system_maintenance.sh"
ssh $SSH_OPTS "${VM_USER}@${VM_HOST}" 'sudo -n install -o root -g root -m 755 /tmp/system_maintenance.sh /opt/maintenance/system_maintenance.sh && rm /tmp/system_maintenance.sh'
'''
        }
      }
    }
    stage('Run maintenance') {
      steps {
        sshagent(credentials: [env.SSH_CREDENTIALS_ID]) {
          sh '''#!/bin/bash
set -euo pipefail
ssh -o BatchMode=yes -o StrictHostKeyChecking=yes "${VM_USER}@${VM_HOST}" "sudo -n ${REMOTE_SCRIPT}"
'''
        }
      }
    }
    stage('Verify') {
      steps {
        sshagent(credentials: [env.SSH_CREDENTIALS_ID]) {
          sh '''#!/bin/bash
set -euo pipefail
ssh -o BatchMode=yes -o StrictHostKeyChecking=yes "${VM_USER}@${VM_HOST}" 'sudo -n systemctl is-enabled nginx && sudo -n systemctl is-active nginx && sudo -n tail -n 1 /var/log/system_maintenance.log | grep -F "End of Run"'
'''
        }
      }
    }
  }
  post {
    success { echo 'Maintenance deployed, executed, and verified successfully.' }
    failure { echo 'Pipeline failed. Review the Jenkins console and VM maintenance log.' }
  }
}
