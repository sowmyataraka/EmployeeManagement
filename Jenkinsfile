
// pipeline {

//     agent any

//     tools {
//         jdk 'JDK21'
//         maven 'Maven3'
//     }

//     options {
//         timestamps()
//         disableConcurrentBuilds()
//         skipDefaultCheckout(true)
//         buildDiscarder(logRotator(numToKeepStr: '10'))
//     }

//     stages {

//         // 1. Checkout source code
//         stage('Checkout') {
//             steps {
//                 echo "Branch: ${env.BRANCH_NAME}"
//                 echo "Pull Request: ${env.CHANGE_ID ?: 'Not a PR'}"
//                 echo "PR Target: ${env.CHANGE_TARGET ?: 'N/A'}"

//                 checkout scm
//             }
//         }

//         // 2. Verify Java and Maven
//         stage('Check Java Environment') {
//             steps {
//                 sh '''
//                     echo "========== JAVA =========="
//                     echo "JAVA_HOME=$JAVA_HOME"
//                     java -version

//                     echo "========== JAVAC =========="
//                     javac -version

//                     echo "========== MAVEN =========="
//                     mvn -version

//                     echo "========== COMPILER =========="
//                     which javac
//                 '''
//             }
//         }

//         // 3. Compile application
//         stage('Compile') {
//             steps {
//                 echo 'Compiling Employee Management application'
//                 sh 'mvn -B clean compile'
//             }
//         }

//         // 4. Unit testing and JaCoCo coverage
//         stage('Unit Testing') {
//             steps {
//                 echo 'Running unit tests and generating JaCoCo report'

//                 sh '''
//                     mvn -B \
//                       org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
//                       test \
//                       org.jacoco:jacoco-maven-plugin:0.8.13:report
//                 '''
//             }
//         }

//         // 5. Full test suite on main branch
//         //  stage('Full Test Suite') {
//         //     when {
//         //         expression {
//         //             env.BRANCH_NAME == 'main'
//         //         }
//         //     }

//         //     steps {
//         //         echo 'Running Full Test Suite'
//         //         sh 'mvn -B verify'
//         //     }
//         // } 
//         stage('Full Test Suite') {
//     when {
//         expression {
//             env.GIT_BRANCH == 'origin/main' ||
//             env.GIT_BRANCH == 'main'
//         }
//     }

//     steps {
//         echo 'Running Full Test Suite'
//         sh 'mvn -B verify'
//     }
// }




//         // 6. Package Spring Boot application
//         // stage('Package Application') {
//         //     when {
//         //         anyOf {
//         //             branch 'release/*'
//         //             branch 'main'
//         //             branch 'hotfix/*'
//         //         }
//         //     }

//         //     steps {
//         //         echo 'Packaging Employee Management application'

//         //         sh 'mvn -B package -DskipTests'
//         //     }
//         // }
//          stage('Package Application') {
//     when {
//         anyOf {
//             branch pattern: 'release/*', comparator: 'GLOB'
//             branch 'main'
//             branch pattern: 'hotfix/*', comparator: 'GLOB'
//         }
//     }

//     steps {
//         echo 'Building Spring Boot Application'

//         sh '''
//             mvn clean install -DskipTests=true
//         '''

//         echo 'Application packaged successfully'

//     }
// }

//         // 7. Archive JAR
//         stage('Archive Application') {
//             when {
//                 anyOf {
//                     branch 'release/*'
//                     branch 'main'
//                     branch 'hotfix/*'
//                 }
//             }

//             steps {
//                 archiveArtifacts(
//                     artifacts: 'target/*.jar',
//                     fingerprint: true
//                 )
//             }
//         }
//     }

//     post {

//         always {
//             echo 'Publishing test and coverage reports'

//             // Publish JUnit test reports
//             junit(
//                 testResults: 'target/surefire-reports/TEST-*.xml',
//                 allowEmptyResults: true
//             )

//             // Publish JaCoCo coverage
//             script {
//                 if (fileExists('target/site/jacoco/jacoco.xml')) {

//                     recordCoverage(
//                         tools: [[
//                             parser: 'JACOCO',
//                             pattern: 'target/site/jacoco/jacoco.xml'
//                         ]],

//                         id: 'jacoco',
//                         name: 'JaCoCo Code Coverage'
//                     )

//                 } else {
//                     echo 'JaCoCo XML report not found'
//                 }
//             }

//             // Archive HTML coverage report
//             archiveArtifacts(
//                 artifacts: 'target/site/jacoco/**',
//                 allowEmptyArchive: true,
//                 fingerprint: true
//             )
//         }

//         success {
//             echo "SUCCESS: Pipeline completed for ${env.BRANCH_NAME}"
//         }

//         failure {
//             echo "FAILURE: Pipeline failed for ${env.BRANCH_NAME}"
//             echo 'Check Jenkins console output and test reports.'
//         }

//         cleanup {
//             echo 'Pipeline execution completed.'
//         }
//     }
// }


// pipeline {

//     agent any

//     tools {
//         jdk 'JDK21'
//         maven 'Maven3'
//     }

//     options {
//         timestamps()
//         disableConcurrentBuilds()
//         skipDefaultCheckout(true)
//         buildDiscarder(logRotator(numToKeepStr: '10'))
//     }

//     stages {

//         stage('Checkout') {
//             steps {
//                 echo "Branch: ${env.BRANCH_NAME}"
//                 checkout scm
//             }
//         }

//         stage('Check Java Environment') {
//             steps {
//                 sh '''
//                     java -version
//                     javac -version
//                     mvn -version
//                 '''
//             }
//         }

//         stage('Compile and Test') {
//             steps {
//                 echo 'Compiling and running tests with JaCoCo'

//                 sh '''
//                     mvn -B clean \
//                       org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
//                       verify \
//                       org.jacoco:jacoco-maven-plugin:0.8.13:report
//                 '''

//                 sh '''
//                     test -f target/site/jacoco/jacoco.xml
//                     test -f target/site/jacoco/index.html
//                 '''
//             }
//         }
        
// // stage('SonarQube Analysis') {
// //     steps {
// //         echo 'Starting SonarQube analysis'

// //         withSonarQubeEnv('sonar-server') {
// //             sh '''
// //                 mvn sonar:sonar
// //             '''
// //         }
// //     }
// // }
// stage('SonarQube Analysis') {
//     steps {
//         echo 'Starting SonarQube analysis'

//         withSonarQubeEnv('sonar-server') {
//             sh '''
//                 mvn -B clean \
//                 org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar \
//                 -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
//             '''
//         }
//     }
// }

    

//         stage('Quality Gate') {
//             steps {
//                 echo 'Waiting for SonarQube Quality Gate'

//                 timeout(time: 10, unit: 'MINUTES') {
//                     script {
//                         def qualityGate =
//                             waitForQualityGate()

//                         echo "Quality Gate: ${qualityGate.status}"

//                         if (qualityGate.status != 'OK') {
//                             error(
//                                 "Pipeline failed: SonarQube Quality Gate is ${qualityGate.status}"
//                             )
//                         }
//                     }
//                 }
//             }
//         }

//         stage('Package Application') {
//             when {
//                 anyOf {
//                     branch 'main'
//                     branch pattern: 'release/*', comparator: 'GLOB'
//                     branch pattern: 'hotfix/*', comparator: 'GLOB'
//                 }
//             }

//             steps {
//                 echo 'Packaging Employee Management application'

//                 sh 'mvn -B package -DskipTests'

//                 echo 'Application packaged successfully'
//             }
//         }

//         stage('Archive Application') {
//             when {
//                 anyOf {
//                     branch 'main'
//                     branch pattern: 'release/*', comparator: 'GLOB'
//                     branch pattern: 'hotfix/*', comparator: 'GLOB'
//                 }
//             }

//             steps {
//                 archiveArtifacts(
//                     artifacts: 'target/*.jar',
//                     fingerprint: true
//                 )
//             }
//         }
//     }

//     post {

//         always {
//             echo 'Publishing test and coverage reports'

//             junit(
//                 testResults: 'target/*-reports/TEST-*.xml',
//                 allowEmptyResults: true
//             )

//             script {
//                 if (fileExists('target/site/jacoco/jacoco.xml')) {

//                     recordCoverage(
//                         tools: [[
//                             parser: 'JACOCO',
//                             pattern: 'target/site/jacoco/jacoco.xml'
//                         ]],
//                         id: 'jacoco',
//                         name: 'JaCoCo Code Coverage'
//                     )

//                 } else {
//                     echo 'JaCoCo XML report not found'
//                 }
//             }

//             archiveArtifacts(
//                 artifacts: 'target/site/jacoco/**',
//                 allowEmptyArchive: true,
//                 fingerprint: true
//             )
//         }

//         success {
//             echo "SUCCESS: Pipeline completed for ${env.BRANCH_NAME}"
//         }

//         failure {
//             echo "FAILURE: Pipeline failed for ${env.BRANCH_NAME}"
//             echo 'Check Jenkins console output and SonarQube Quality Gate.'
//         }

//         cleanup {
//             echo 'Pipeline execution completed'
//         }
//     }
// }




pipeline {

    agent any

    tools {
        jdk 'JDK21'
        maven 'Maven3'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    stages {

        // 1. Checkout Source Code
        stage('Checkout') {
            steps {
                echo "Checking out branch: ${env.BRANCH_NAME}"
                checkout scm
            }
        }

        // 2. Check Java and Maven
        stage('Check Java Environment') {
            steps {
                echo 'Checking Java and Maven versions'

                sh '''
                    java -version
                    javac -version
                    mvn -version
                '''
            }
        }

        // 3. Compile, Test and Generate JaCoCo Coverage
        stage('Compile and Test') {
            steps {
                echo 'Compiling application and running unit tests'

                sh '''
                    mvn -B clean \
                    org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
                    verify \
                    org.jacoco:jacoco-maven-plugin:0.8.13:report
                '''

                echo 'Checking JaCoCo reports'

                sh '''
                    test -s target/jacoco.exec
                    test -f target/site/jacoco/jacoco.xml
                    test -f target/site/jacoco/index.html
                '''

                echo 'Compilation, testing and coverage completed'
            }

            post {
                always {
                    junit(
                        testResults: 'target/surefire-reports/TEST-*.xml',
                        allowEmptyResults: true
                    )
                }
            }
        }

        // 4. SonarQube Analysis
        stage('SonarQube Analysis') {
            steps {
                echo 'Starting SonarQube Analysis'

                withSonarQubeEnv('sonar-server') {
                    sh '''
                        mvn -B \
                        org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar \
                        -Dsonar.projectKey=employee-management-api \
                        -Dsonar.projectName=EmployeeManagement \
                        -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
                    '''
                }
            }
        }

        // 5. SonarQube Quality Gate
        stage('Quality Gate') {
            steps {
                echo 'Waiting for SonarQube Quality Gate'

                timeout(time: 10, unit: 'MINUTES') {
                    script {
                        def qualityGate = waitForQualityGate()

                        echo "Quality Gate Status: ${qualityGate.status}"

                        if (qualityGate.status != 'OK') {
                            error "SonarQube Quality Gate failed: ${qualityGate.status}"
                        }
                    }
                }
            }
        }

        // 6. Package Application
        stage('Package Application') {
            when {
                anyOf {
                    branch 'main'
                    branch pattern: 'release/*', comparator: 'GLOB'
                    branch pattern: 'hotfix/*', comparator: 'GLOB'
                }
            }

            steps {
                echo 'Packaging Employee Management Application'

                sh '''
                    mvn -B package -DskipTests
                '''

                echo 'Application packaged successfully'
            }
        }

        // 7. Archive Application
        stage('Archive Application') {
            when {
                anyOf {
                    branch 'main'
                    branch pattern: 'release/*', comparator: 'GLOB'
                    branch pattern: 'hotfix/*', comparator: 'GLOB'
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

    // Post Build Actions
    post {

        always {
            echo 'Publishing test and coverage reports'

            script {
                if (fileExists('target/site/jacoco/jacoco.xml')) {

                    recordCoverage(
                        tools: [[
                            parser: 'JACOCO',
                            pattern: 'target/site/jacoco/jacoco.xml'
                        ]],
                        id: 'jacoco',
                        name: 'JaCoCo Code Coverage'
                    )

                } else {
                    echo 'JaCoCo XML report not found'
                }
            }

            archiveArtifacts(
                artifacts: 'target/site/jacoco/**',
                allowEmptyArchive: true,
                fingerprint: true
            )
        }

        success {
            echo "SUCCESS: Pipeline completed for ${env.BRANCH_NAME}"
        }

        failure {
            echo "FAILURE: Pipeline failed for ${env.BRANCH_NAME}"
            echo 'Check Jenkins console output and SonarQube Quality Gate.'
        }

        cleanup {
            echo 'Pipeline execution completed'
        }
    }
}


