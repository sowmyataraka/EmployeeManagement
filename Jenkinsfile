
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

//         // 1. Checkout Source Code
//         stage('Checkout') {
//             steps {
//                 echo "Checking out branch: ${env.BRANCH_NAME}"
//                 checkout scm
//             }
//         }

//         // 2. Check Java and Maven
//         stage('Check Java Environment') {
//             steps {
//                 echo 'Checking Java and Maven versions'

//                 sh '''
//                     java -version
//                     javac -version
//                     mvn -version
//                 '''
//             }
//         }

//         // 3. Compile, Test and Generate JaCoCo Coverage
//         stage('Compile and Test') {
//             steps {
//                 echo 'Compiling application and running unit tests'

//                 sh '''
//                     mvn -B clean \
//                     org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
//                     verify \
//                     org.jacoco:jacoco-maven-plugin:0.8.13:report
//                 '''

//                 echo 'Checking JaCoCo reports'

//                 sh '''
//                     test -s target/jacoco.exec
//                     test -f target/site/jacoco/jacoco.xml
//                     test -f target/site/jacoco/index.html
//                 '''

//                 echo 'Compilation, testing and coverage completed'
//             }

//             post {
//                 always {
//                     junit(
//                         testResults: 'target/surefire-reports/TEST-*.xml',
//                         allowEmptyResults: true
//                     )
//                 }
//             }
//         }

//         // 4. SonarQube Analysis
//         stage('SonarQube Analysis') {
//             steps {
//                 echo 'Starting SonarQube Analysis'

//                 withSonarQubeEnv('sonar-server') {
//                     sh '''
//                         mvn -B \
//                         org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar \
//                         -Dsonar.projectKey=employee-management-api \
//                         -Dsonar.projectName=EmployeeManagement \
//                         -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
//                     '''
//                 }
//             }
//         }

//         // 5. SonarQube Quality Gate
//         stage('Quality Gate') {
//             steps {
//                 echo 'Waiting for SonarQube Quality Gate'

//                 timeout(time: 10, unit: 'MINUTES') {
//                     script {
//                         def qualityGate = waitForQualityGate()

//                         echo "Quality Gate Status: ${qualityGate.status}"

//                         if (qualityGate.status != 'OK') {
//                             error "SonarQube Quality Gate failed: ${qualityGate.status}"
//                         }
//                     }
//                 }
//             }
//         }

    //     // 6. Package Application
    //     stage('Package Application') {
    //         when {
    //             anyOf {
    //                 branch 'main'
    //                 branch pattern: 'release/*', comparator: 'GLOB'
    //                 branch pattern: 'hotfix/*', comparator: 'GLOB'
    //             }
    //         }

    //         steps {
    //             echo 'Packaging Employee Management Application'

    //             sh '''
    //                 mvn -B package -DskipTests
    //             '''

    //             echo 'Application packaged successfully'
    //         }
    //     }

    //     // 7. Archive Application
    //     stage('Archive Application') {
    //         when {
    //             anyOf {
    //                 branch 'main'
    //                 branch pattern: 'release/*', comparator: 'GLOB'
    //                 branch pattern: 'hotfix/*', comparator: 'GLOB'
    //             }
    //         }

    //         steps {
    //             echo 'Archiving application JAR'

    //             archiveArtifacts(
    //                 artifacts: 'target/*.jar',
    //                 fingerprint: true
    //             )
    //         }
    //     }
    // }

//     // Post Build Actions
//     post {

//         always {
//             echo 'Publishing test and coverage reports'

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

//         // 1. Checkout Source Code
//         stage('Checkout') {
//             steps {
//                 echo "Checking out branch: ${env.BRANCH_NAME}"
//                 checkout scm
//             }
//         }

//         // 2. Check Java and Maven
//         stage('Check Java Environment') {
//             steps {
//                 echo 'Checking Java and Maven versions'

//                 sh '''
//                     java -version
//                     javac -version
//                     mvn -version
//                 '''
//             }
//         }

//         // 3. Compile, Test and Generate JaCoCo Coverage
//         stage('Compile and Test') {
//             steps {
//                 echo 'Compiling application and running unit tests'

//                 sh '''
//                     mvn -B clean \
//                     org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
//                     verify \
//                     org.jacoco:jacoco-maven-plugin:0.8.13:report
//                 '''

//                 echo 'Checking JaCoCo reports'

//                 sh '''
//                     test -s target/jacoco.exec
//                     test -f target/site/jacoco/jacoco.xml
//                     test -f target/site/jacoco/index.html
//                 '''

//                 echo 'Compilation, testing and coverage completed'
//             }

//             post {
//                 always {
//                     junit(
//                         testResults: 'target/surefire-reports/TEST-*.xml',
//                         allowEmptyResults: true
//                     )
//                 }
//             }
//         }

//         // 4. SonarQube Analysis
//         stage('SonarQube Analysis') {
//             steps {
//                 echo 'Starting SonarQube Analysis'

//                 withSonarQubeEnv('sonar-server') {
//                     sh '''
//                         mvn -B \
//                         org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar \
//                         -Dsonar.projectKey=employee-management-api \
//                         -Dsonar.projectName=EmployeeManagement \
//                         -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
//                     '''
//                 }
//             }
//         }

//         // 5. SonarQube Quality Gate
//         // stage('Quality Gate') {
//         //     steps {
//         //         echo 'Waiting for SonarQube Quality Gate'

//         //         timeout(time: 10, unit: 'MINUTES') {
//         //             script {
//         //                 def qualityGate = waitForQualityGate()

//         //                 echo "Quality Gate Status: ${qualityGate.status}"

//         //                 if (qualityGate.status != 'OK') {
//         //                     error "SonarQube Quality Gate failed: ${qualityGate.status}"
//         //                 }
//         //             }
//         //         }
//         //     }
//         // }
        
// stage('Quality Gate') {
//     steps {
//         echo 'Waiting for SonarQube Quality Gate result...'

//         timeout(time: 5, unit: 'MINUTES') {
//             script {
//                 def qualityGate = waitForQualityGate()

//                 if (qualityGate.status == 'OK') {
//                     echo 'QUALITY GATE: PASSED'
//                     echo 'SonarQube Quality Gate Status: SUCCESS'
//                 } else {
//                     echo "QUALITY GATE: FAILED - ${qualityGate.status}"
//                     error "SonarQube Quality Gate failed!"
//                 }
//             }
//         }
//     }
// }


//         // 6. Package Application
//         stage('Package Application') {
//             steps {
//                 echo 'Packaging Employee Management Application'

//                 sh 'mvn -B package -DskipTests'

//                 echo 'Application packaged successfully'
//             }
//         }

//         // 7. Archive Application
//         stage('Archive Application') {
//             steps {
//                 echo 'Archiving application JAR'

//                 archiveArtifacts(
//                     artifacts: 'target/*.jar',
//                     fingerprint: true
//                 )
//             }
//         }
//     }

//     // Post Build Actions
//     post {

//         always {
//             echo 'Publishing test and coverage reports'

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

        stage('Checkout') {
            steps {
                echo "Checking out branch: ${env.BRANCH_NAME}"
                checkout scm
            }
        }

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

        stage('Compile and Test') {
            steps {
                echo 'Compiling application and running unit tests'

                sh '''
                    mvn -B clean \
                    org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
                    verify \
                    org.jacoco:jacoco-maven-plugin:0.8.13:report
                '''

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

        stage('Quality Gate') {
            steps {
                echo 'Waiting for SonarQube Quality Gate result'

                timeout(time: 5, unit: 'MINUTES') {

                    script {

                        def qualityGate = waitForQualityGate()

                        echo "Quality Gate Status: ${qualityGate.status}"

                        if (qualityGate.status != 'OK') {
                            error "SonarQube Quality Gate failed: ${qualityGate.status}"
                        }

                        echo 'QUALITY GATE: PASSED'
                    }
                }
            }
        }

        stage('Package Application') {
            steps {
                echo 'Packaging Employee Management Application'

                sh 'mvn -B package -DskipTests'

                echo 'Application packaged successfully'
            }
        }

        stage('Archive Application') {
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
            echo 'Check Jenkins console output and SonarQube connectivity.'
        }

        cleanup {
            echo 'Pipeline execution completed'
        }
    }
}