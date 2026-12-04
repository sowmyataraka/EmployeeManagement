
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

        // 1. Checkout
        stage('Checkout') {
            steps {
                echo "Branch: ${env.BRANCH_NAME}"
                echo "Pull Request ID: ${env.CHANGE_ID ?: 'Not a PR'}"
                echo "PR Target: ${env.CHANGE_TARGET ?: 'N/A'}"

                checkout scm
            }
        }

        // 2. Compile
        stage('Compile') {
            steps {
                echo 'Compiling Employee Management application'

                sh 'mvn -B clean compile'
            }
        }

        // 3. Unit Testing
        stage('Unit Testing') {
            steps {
                echo 'Running EmployeeServiceTest'

                sh 'mvn -B -Dtest=EmployeeServiceTest test'
            }
        }

        // 4. Full Test Suite
        stage('Full Test Suite') {
            when {
                anyOf {
                    branch 'develop'
                    branch pattern: 'release/.*', comparator: 'REGEXP'
                    branch 'main'
                    branch pattern: 'hotfix/.*', comparator: 'REGEXP'
                    changeRequest()
                }
            }
            steps {
                echo 'Running complete unit test suite'

                sh 'mvn -B test'
            }
        }

        // 5. API Integration Testing
        stage('API Integration Testing') {
            when {
                anyOf {
                    branch 'develop'
                    branch pattern: 'release/.*', comparator: 'REGEXP'
                    branch 'main'
                    branch pattern: 'hotfix/.*', comparator: 'REGEXP'
                }
            }
            steps {
                echo 'API Integration Testing'

                echo 'Integration tests are not implemented yet'
            }
        }

        // 6. JaCoCo Code Coverage
        stage('Code Coverage') {
            when {
                anyOf {
                    branch 'develop'
                    branch pattern: 'release/.*', comparator: 'REGEXP'
                    branch 'main'
                    branch pattern: 'hotfix/.*', comparator: 'REGEXP'
                    changeRequest()
                }
            }
            steps {
                echo 'Generating JaCoCo coverage report'

                sh 'mvn -B jacoco:report'

                sh '''
                    test -f target/site/jacoco/jacoco.xml
                    echo "JaCoCo report generated successfully"
                '''
            }
        }

        // 7. SonarQube Analysis
        stage('SonarQube Analysis') {
            when {
                anyOf {
                    branch 'develop'
                    branch pattern: 'release/.*', comparator: 'REGEXP'
                    branch 'main'
                    branch pattern: 'hotfix/.*', comparator: 'REGEXP'
                    changeRequest()
                }
            }
            steps {
                echo 'Starting SonarQube analysis'

                withSonarQubeEnv('SonarQube') {
                    sh '''
                        mvn -B sonar:sonar \
                        -Dsonar.projectKey=employee-management-api \
                        -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
                    '''
                }
            }
        }

        // 8. Quality Gate
        stage('Quality Gate') {
            when {
                anyOf {
                    branch 'develop'
                    branch pattern: 'release/.*', comparator: 'REGEXP'
                    branch 'main'
                    branch pattern: 'hotfix/.*', comparator: 'REGEXP'
                    changeRequest()
                }
            }
            steps {
                echo 'Waiting for SonarQube Quality Gate'

                timeout(time: 10, unit: 'MINUTES') {
                    script {
                        def qualityGate = waitForQualityGate(
                            abortPipeline: true
                        )

                        echo "Quality Gate: ${qualityGate.status}"
                    }
                }
            }
        }

        // 9. Package Application
        stage('Package Application') {
            when {
                anyOf {
                    branch pattern: 'release/.*', comparator: 'REGEXP'
                    branch 'main'
                    branch pattern: 'hotfix/.*', comparator: 'REGEXP'
                }
            }
            steps {
                echo 'Packaging Employee Management application'

                sh 'mvn -B package -DskipTests'
            }
        }

        // 10. Archive Application
        stage('Archive Application') {
            when {
                anyOf {
                    branch pattern: 'release/.*', comparator: 'REGEXP'
                    branch 'main'
                    branch pattern: 'hotfix/.*', comparator: 'REGEXP'
                }
            }
            steps {
                echo 'Archiving application JAR'

                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    fingerprint: true
                )
            }
        }
    }

    post {

        always {
            echo 'Publishing test reports'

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
            echo "SUCCESS: Pipeline completed for ${env.BRANCH_NAME}"
        }

        failure {
            echo "FAILURE: Pipeline failed for ${env.BRANCH_NAME}"
            echo 'Check Jenkins console output and test reports.'
        }

        cleanup {
            echo 'Pipeline execution completed.'
        }
    }
}
