
```groovy
pipeline {

    agent {
        label 'employee-1'
    }

    tools {
        maven 'Maven3'
    }

    environment {
        JAVA_HOME = '/usr/lib/jvm/java-21-openjdk-21.0.13.1.2-1.2.el9.x86_64'
        PATH = "${JAVA_HOME}/bin:${env.PATH}"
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
                sh '''
                    echo "JAVA_HOME=$JAVA_HOME"
                    which java
                    which javac
                    java -version
                    javac -version
                    mvn -version
                '''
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
```