# Example: Advanced Multi-Stage Jenkins Pipeline
# Gunakan ini sebagai template untuk pipeline yang lebih kompleks

pipeline {
    agent any
    
    // Environment variables
    environment {
        APP_NAME = 'my-application'
        BUILD_VERSION = "${BUILD_NUMBER}"
        WORKSPACE_PATH = "${WORKSPACE}"
        DOCKER_REGISTRY = 'docker.io'
        deployment_status = 'pending'
    }
    
    // Build options
    options {
        // Keep 30 builds
        buildDiscarder(logRotator(numToKeepStr: '30'))
        
        // Add timestamps before each log line
        timestamps()
        
        // 30 minutes timeout
        timeout(time: 30, unit: 'MINUTES')
        
        // Disable concurrent builds for this job
        disableConcurrentBuilds()
    }
    
    // Parameters (optional interactive input)
    parameters {
        choice(
            name: 'ENVIRONMENT',
            choices: ['Local', 'Development', 'Staging', 'Production'],
            description: 'Select deployment environment'
        )
        booleanParam(
            name: 'RUN_TESTS',
            defaultValue: true,
            description: 'Run test suite'
        )
        string(
            name: 'DEPLOY_VERSION',
            defaultValue: 'latest',
            description: 'Version to deploy'
        )
    }
    
    // Triggers (when to run this pipeline)
    triggers {
        // Trigger on push to main branch
        githubPush()
        
        // Poll SCM every 5 minutes
        // pollSCM('H/5 * * * *')
        
        // Trigger on timer (daily at 2 AM)
        // cron('0 2 * * *')
    }
    
    stages {
        stage('Initialize') {
            steps {
                script {
                    echo "========== Pipeline Initialization =========="
                    echo "Application: ${APP_NAME}"
                    echo "Build Number: ${BUILD_NUMBER}"
                    echo "Version: ${BUILD_VERSION}"
                    echo "Environment: ${params.ENVIRONMENT}"
                    echo "Build URL: ${BUILD_URL}"
                    echo "Workspace: ${WORKSPACE_PATH}"
                    
                    // Display environment info
                    sh '''
                        echo "System Information:"
                        uname -a
                        echo ""
                        echo "Java Version:"
                        java -version
                        echo ""
                        echo "Node Version:"
                        node --version || echo "Node not installed"
                    '''
                    
                    // Set deployment status
                    env.deployment_status = 'In Progress'
                }
            }
        }
        
        stage('Checkout') {
            steps {
                echo "========== Checking out source code =========="
                script {
                    try {
                        // Clone repository
                        checkout scm
                        
                        // Get commit info
                        sh '''
                            echo "Commit Info:"
                            git log -1 --pretty=format:"%H %an %ae %ad %s"
                        '''
                    } catch (Exception e) {
                        echo "Checkout failed: ${e.message}"
                        currentBuild.result = 'FAILURE'
                    }
                }
            }
        }
        
        stage('Build') {
            steps {
                echo "========== Building Application =========="
                script {
                    try {
                        // Example build commands
                        sh '''
                            echo "Building ${APP_NAME}..."
                            
                            # For Node.js project
                            # npm install
                            # npm run build
                            
                            # For Java/Maven
                            # mvn clean package
                            
                            # For Docker
                            # docker build -t ${APP_NAME}:${BUILD_VERSION} .
                            
                            echo "Build successful!"
                        '''
                    } catch (Exception e) {
                        echo "❌ Build failed: ${e.message}"
                        currentBuild.result = 'FAILURE'
                        error("Build stage failed")
                    }
                }
            }
        }
        
        stage('Test') {
            when {
                expression { params.RUN_TESTS == true }
            }
            steps {
                echo "========== Running Tests =========="
                script {
                    try {
                        sh '''
                            echo "Running test suite..."
                            
                            # Example test commands
                            # npm test
                            # mvn test
                            # pytest
                            
                            echo "✓ All tests passed!"
                        '''
                    } catch (Exception e) {
                        echo "⚠ Tests failed: ${e.message}"
                        // Don't fail build on test failure
                        // currentBuild.result = 'UNSTABLE'
                    }
                }
            }
        }
        
        stage('Code Quality') {
            steps {
                echo "========== Code Quality Analysis =========="
                script {
                    sh '''
                        echo "Running code quality checks..."
                        
                        # Example: SonarQube
                        # sonar-scanner
                        
                        # Example: ESLint
                        # npm run lint
                        
                        # Example: Checkstyle
                        # mvn checkstyle:check
                        
                        echo "Code quality check completed"
                    '''
                }
            }
        }
        
        stage('Security Scan') {
            steps {
                echo "========== Security Scanning =========="
                script {
                    sh '''
                        echo "Running security scans..."
                        
                        # Example: Dependency check
                        # dependency-check.sh
                        
                        # Example: SonarQube security
                        # sonar-scanner -Dsonar.projectKey=security
                        
                        echo "Security scan completed"
                    '''
                }
            }
        }
        
        stage('Build Artifact') {
            when {
                branch 'main'
            }
            steps {
                echo "========== Building Artifact =========="
                script {
                    sh '''
                        echo "Creating artifact..."
                        
                        # Create artifact
                        # tar -czf ${APP_NAME}-${BUILD_VERSION}.tar.gz dist/
                        
                        # Or Docker image
                        # docker build -t ${APP_NAME}:${BUILD_VERSION} .
                        # docker tag ${APP_NAME}:${BUILD_VERSION} ${APP_NAME}:latest
                        
                        echo "Artifact created successfully"
                    '''
                }
            }
        }
        
        stage('Deploy to Dev') {
            when {
                expression { 
                    params.ENVIRONMENT == 'Development' || params.ENVIRONMENT == 'Local'
                }
            }
            steps {
                echo "========== Deploying to Development =========="
                script {
                    sh '''
                        echo "Deploying to development environment..."
                        
                        # Example deployments
                        # docker-compose up -d
                        # kubectl apply -f k8s/dev/
                        # docker run ... (local testing)
                        
                        echo "✓ Deployment to Dev successful"
                    '''
                }
            }
        }
        
        stage('Deploy to Staging') {
            when {
                expression { params.ENVIRONMENT == 'Staging' }
            }
            steps {
                echo "========== Deploying to Staging =========="
                script {
                    sh '''
                        echo "Deploying to staging..."
                        # kubectl apply -f k8s/staging/
                        echo "✓ Staging deployment successful"
                    '''
                }
            }
        }
        
        stage('Deploy to Production') {
            when {
                expression { params.ENVIRONMENT == 'Production' }
            }
            steps {
                echo "========== ⚠️  PRODUCTION DEPLOYMENT =========="
                script {
                    sh '''
                        echo "🚀 Deploying to production..."
                        # kubectl apply -f k8s/prod/
                        echo "✓ Production deployment successful"
                    '''
                }
            }
        }
        
        stage('Smoke Tests') {
            when {
                expression { 
                    params.ENVIRONMENT == 'Staging' || params.ENVIRONMENT == 'Production'
                }
            }
            steps {
                echo "========== Running Smoke Tests =========="
                script {
                    sh '''
                        echo "Running smoke tests..."
                        sleep 5  # Wait for app to start
                        
                        # Test health endpoint
                        curl -f http://localhost:8080/health || exit 1
                        
                        echo "✓ Smoke tests passed"
                    '''
                }
            }
        }
        
        stage('Notification') {
            steps {
                echo "========== Sending Notifications =========="
                script {
                    // Send notifications based on build status
                    sh '''
                        echo "Sending notifications..."
                        
                        # Email notification
                        # emailext subject: "Build ${BUILD_NUMBER} completed",
                        #    body: "Status: ${BUILD_STATUS}",
                        #    to: "team@company.com"
                        
                        # Slack notification
                        # curl -X POST -H 'Content-type: application/json' \\
                        #    --data "{text: \"Build ${BUILD_NUMBER} ${BUILD_STATUS}\"}" \\
                        #    $SLACK_WEBHOOK_URL
                        
                        echo "Notifications sent"
                    '''
                }
            }
        }
    }
    
    // Post build actions
    post {
        always {
            echo "========== Pipeline Cleanup =========="
            script {
                // Always cleanup
                sh '''
                    echo "Running cleanup tasks..."
                    # Clean workspace if needed
                    # rm -rf build/
                    echo "Cleanup completed"
                '''
            }
        }
        
        success {
            echo "✅ PIPELINE COMPLETED SUCCESSFULLY"
            script {
                env.deployment_status = 'Success'
                echo "Build Status: SUCCESS"
            }
        }
        
        failure {
            echo "❌ PIPELINE FAILED"
            script {
                env.deployment_status = 'Failed'
                echo "Build Status: FAILURE"
            }
        }
        
        unstable {
            echo "⚠️ PIPELINE UNSTABLE"
            script {
                echo "Build Status: UNSTABLE (Tests failed but build succeeded)"
            }
        }
        
        aborted {
            echo "🛑 PIPELINE ABORTED"
            script {
                echo "Build Status: ABORTED"
            }
        }
        
        cleanup {
            echo "========== Final Cleanup =========="
            script {
                // Final cleanup
                sh '''
                    echo "Final cleanup..."
                    # Optional: Clear temp files
                    # find . -name ".DS_Store" -delete
                    echo "Done"
                '''
            }
        }
    }
}
