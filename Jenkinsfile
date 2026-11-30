pipeline {
    agent {
        label 'rootless-docker'
    }

    options {
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
        skipDefaultCheckout(true)
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    environment {
        DOCKERHUB_USER = 'azeem1235'

        FRONTEND_IMAGE = 'azeem1235/student-task-frontend:latest'
        BACKEND_IMAGE = 'azeem1235/student-task-backend:latest'

        DEPLOY_ENV = '/home/user/.config/student-task-manager/deploy.env'
    }

    stages {

        // 1. Checkout source code from GitHub

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        // 2. Check deployment configuration

        stage('Check Configuration') {
            steps {
                script {
                    env.COMPOSE_PROJECT_NAME = sh(
                        returnStdout: true,
                        script: '''
                            set -eu

                            docker inspect student-task-postgres \
                              --format '{{ index .Config.Labels "com.docker.compose.project" }}'
                        '''
                    ).trim()

                    if (!env.COMPOSE_PROJECT_NAME ||
                        env.COMPOSE_PROJECT_NAME == '<no value>') {

                        error('Existing PostgreSQL Compose project not found.')
                    }

                    echo "Existing Compose project: ${env.COMPOSE_PROJECT_NAME}"
                }

                sh '''
                    set -eu

                    test -r "$DEPLOY_ENV"

                    ln -sfn "$DEPLOY_ENV" backend/.env

                    docker compose \
                      -p "$COMPOSE_PROJECT_NAME" \
                      --env-file "$DEPLOY_ENV" \
                      config --quiet
                '''
            }
        }

        // 3. Run backend automated tests

        stage('Backend Tests') {
            steps {
                sh '''
                    set -eu

                    docker run --rm \
                      -v "$WORKSPACE/backend:/app" \
                      -w /app \
                      -e JWT_SECRET=test-only-secret \
                      node:24-bookworm-slim \
                      sh -c "npm ci && npm test"
                '''
            }
        }

        // 4. Build frontend and backend Docker images

        stage('Build Docker Images') {
            steps {
                sh '''
                    set -eu

                    docker build \
                      -t "$FRONTEND_IMAGE" \
                      ./frontend

                    docker build \
                      -t "$BACKEND_IMAGE" \
                      ./backend
                '''
            }
        }

        // 5. Push images to Docker Hub

        stage('Push Images to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DH_USER',
                        passwordVariable: 'DH_TOKEN'
                    )
                ]) {
                    sh '''
                        set -eu
                        set +x

                        trap 'docker logout >/dev/null 2>&1 || true' EXIT

                        echo "$DH_TOKEN" | docker login \
                          -u "$DH_USER" \
                          --password-stdin

                        echo "Pushing frontend image..."

                        docker push "$FRONTEND_IMAGE"

                        echo "Pushing backend image..."

                        docker push "$BACKEND_IMAGE"

                        echo "Both images pushed successfully."
                    '''
                }
            }
        }

        // 6. CD - Pull images from Docker Hub

        stage('CD - Pull Images') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DH_USER',
                        passwordVariable: 'DH_TOKEN'
                    )
                ]) {
                    sh '''
                        set -eu
                        set +x

                        trap 'docker logout >/dev/null 2>&1 || true' EXIT

                        echo "$DH_TOKEN" | docker login \
                          -u "$DH_USER" \
                          --password-stdin

                        docker compose \
                          -p "$COMPOSE_PROJECT_NAME" \
                          --env-file "$DEPLOY_ENV" \
                          pull frontend backend

                        echo "Docker Hub images pulled successfully."
                    '''
                }
            }
        }

        // 7. CD - Deploy application

        stage('CD - Deploy Application') {
            steps {
                sh '''
                    set -eu

                    docker compose \
                      -p "$COMPOSE_PROJECT_NAME" \
                      --env-file "$DEPLOY_ENV" \
                      up -d \
                      --no-build \
                      --wait \
                      --wait-timeout 120 \
                      postgres backend frontend pgadmin

                    echo "Application deployment completed."
                '''
            }
        }

        // 8. Verify application health

        stage('Application Health Check') {
            steps {
                sh '''
                    set -eu

                    echo "Checking frontend and backend..."

                    for attempt in $(seq 1 30); do

                        if curl -fsS --max-time 5 \
                          http://localhost:3000/ > /dev/null; then

                            status=$(curl -s --max-time 5 \
                              -o /dev/null \
                              -w '%{http_code}' \
                              http://localhost:3000/api/tasks || true)

                            if [ "$status" = "401" ]; then

                                echo "Frontend is responding."
                                echo "Backend API is responding."
                                echo "Application health check passed."

                                exit 0
                            fi
                        fi

                        echo "Waiting for application... Attempt $attempt"

                        sleep 2
                    done

                    echo "Application health check failed."

                    exit 1
                '''
            }
        }
    }

    post {

        success {
            echo '''
                ==========================================
                STUDENT TASK MANAGER CI/CD SUCCESSFUL!
                ==========================================
                Frontend and backend images pushed to Docker Hub.
                Application deployed successfully.
                Health check passed.
                ==========================================
            '''
        }

        failure {
            echo '''
                ==========================================
                STUDENT TASK MANAGER CI/CD FAILED!
                ==========================================
                Please check the Jenkins Console Output.
                ==========================================
            '''
        }
    }
}
