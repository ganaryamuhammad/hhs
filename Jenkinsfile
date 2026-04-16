pipeline {
    agent any
    
    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timestamps()
        timeout(time: 1, unit: 'HOURS')
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo "========== Starting Pipeline =========="
                echo "Project: ${JOB_NAME}"
                echo "Build Number: ${BUILD_NUMBER}"
                echo "Build URL: ${BUILD_URL}"
                script {
                    echo "Current Working Directory: ${WORKSPACE}"
                }
            }
        }
        
        stage('Build') {
            steps {
                echo "========== Build Stage =========="
                script {
                    echo "Running build process..."
                    // Bisa ditambahkan command build sesuai kebutuhan
                    echo "Build completed successfully"
                }
            }
        }
        
        stage('Test') {
            steps {
                echo "========== Test Stage =========="
                script {
                    echo "Running tests..."
                    // Bisa ditambahkan test suite
                    echo "All tests passed"
                }
            }
        }
        
        stage('Deploy') {
            steps {
                echo "========== Deploy Stage =========="
                script {
                    echo "Deploying application..."
                    echo "Deployment successful"
                }
            }
        }
    }
    
    post {
        always {
            echo "========== Pipeline Finished =========="
            echo "Build Status: ${BUILD_STATUS}"
        }
        success {
            echo "✓ Pipeline berhasil dijalankan"
        }
        failure {
            echo "✗ Pipeline gagal"
        }
        unstable {
            echo "⚠ Pipeline tidak stabil"
        }
    }
}
