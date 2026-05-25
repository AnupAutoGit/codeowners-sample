// Declarative Jenkins pipeline for myapp
// Stages: checkout -> lint -> test -> build -> scan -> push -> deploy

pipeline {
    agent {
        kubernetes {
            yaml '''
              apiVersion: v1
              kind: Pod
              spec:
                containers:
                  - name: builder
                    image: gcr.io/kaniko-project/executor:v1.23.0-debug
                    command: ["/busybox/sh", "-c", "sleep infinity"]
                    tty: true
                  - name: python
                    image: python:3.12-slim
                    command: ["sleep", "infinity"]
                    tty: true
            '''
        }
    }

    options {
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
        timestamps()
        ansiColor('xterm')
    }

    environment {
        IMAGE_REPO   = 'ghcr.io/anup-org/myapp'
        IMAGE_TAG    = "${env.BRANCH_NAME == 'main' ? "v${env.BUILD_NUMBER}" : "pr-${env.CHANGE_ID ?: env.BUILD_NUMBER}"}"
        REGISTRY_CRED = credentials('ghcr-push-token')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git rev-parse --short HEAD > .git-sha'
            }
        }

        stage('Lint & Type-check') {
            parallel {
                stage('ruff') {
                    steps {
                        container('python') {
                            sh 'pip install --quiet ruff && ruff check .'
                        }
                    }
                }
                stage('mypy') {
                    steps {
                        container('python') {
                            sh 'pip install --quiet mypy && mypy src/'
                        }
                    }
                }
            }
        }

        stage('Test') {
            steps {
                container('python') {
                    sh 'pip install --quiet -r requirements-dev.txt && pytest -q --junitxml=test-results.xml'
                }
            }
            post {
                always { junit 'test-results.xml' }
            }
        }

        stage('Build image') {
            steps {
                container('builder') {
                    sh """
                      /kaniko/executor \\
                        --context=\$(pwd) \\
                        --destination=\${IMAGE_REPO}:\${IMAGE_TAG} \\
                        --cache=true
                    """
                }
            }
        }

        stage('Vulnerability scan') {
            steps {
                sh "trivy image --severity HIGH,CRITICAL --exit-code 1 \${IMAGE_REPO}:\${IMAGE_TAG}"
            }
        }

        stage('Deploy to staging') {
            when { branch 'main' }
            steps {
                sh "kubectl set image deployment/myapp myapp=\${IMAGE_REPO}:\${IMAGE_TAG} -n myapp-staging"
                sh "kubectl rollout status deployment/myapp -n myapp-staging --timeout=5m"
            }
        }
    }

    post {
        success {
            slackSend channel: '#deploys', color: 'good',
                message: "✓ myapp ${env.IMAGE_TAG} built (#${env.BUILD_NUMBER})"
        }
        failure {
            slackSend channel: '#deploys', color: 'danger',
                message: "✗ myapp build #${env.BUILD_NUMBER} failed: ${env.BUILD_URL}"
        }
    }
}
