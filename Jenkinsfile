
pipeline {

    agent {
        label 'employee-1'
    }

    tools {
        jdk 'JDK-21'
        maven 'Maven3'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    stages {

        stage('Check Environment') {
            steps {
                echo 'Checking Java and Maven versions'
                sh 'java -version'
                sh 'mvn -version'
            }
        }

        stage('Checkout') {
            steps {
                echo 'Checking out Employee Management project'
                checkout scm
            }
        }

        stage('Compile') {
            steps {
                echo 'Compiling application'
                sh 'mvn -B clean compile'
            }
        }

        stage('Unit Testing') {
            steps {
                echo 'Running unit tests'
                sh 'mvn -B test'
            }
        }

        stage('Code Coverage') {
            steps {
                echo 'Generating JaCoCo report'
                sh 'mvn -B jacoco:report'

                sh '''
                    test -f target/site/jacoco/jacoco.xml
                    echo "JaCoCo report generated"
                '''
            }
        }

        stage('Package Application') {
            steps {
                echo 'Packaging application'
                sh 'mvn -B package -DskipTests'
            }
        }

        stage('Archive Application') {
            steps {
                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    fingerprint: true,
                    allowEmptyArchive: true
                )
            }
        }
    }

    post {
        always {
            junit(
                testResults: 'target/surefire-reports/TEST-*.xml',
                allowEmptyResults: true
            )

            archiveArtifacts(
                artifacts: 'target/site/jacoco/**',
                allowEmptyArchive: true
            )
        }

        success {
            echo 'SUCCESS: Employee Management pipeline completed!'
        }

        failure {
            echo 'FAILURE: Check the Console Output for details.'
        }

        cleanup {
            echo 'Pipeline execution completed.'
        }
    }
}
