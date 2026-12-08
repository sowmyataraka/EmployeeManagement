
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
//         stage('Package Application') {
//             when {
//                 anyOf {
//                     branch 'release/*'
//                     branch 'main'
//                     branch 'hotfix/*'
//                 }
//             }

//             steps {
//                 echo 'Packaging Employee Management application'

//                 sh 'mvn -B package -DskipTests'
//             }
//         }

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

    environment {
        DETECTED_BRANCH = ''
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm

                script {
                    def gitBranch = env.GIT_BRANCH ?: ''

                    // Remove remote prefix, e.g. origin/main -> main
                    gitBranch = gitBranch.replaceFirst(/^origin\//, '')

                    if (!gitBranch) {
                        error("Unable to detect Git branch. Check Jenkins SCM configuration.")
                    }

                    env.DETECTED_BRANCH = gitBranch

                    echo "Detected Branch: ${env.DETECTED_BRANCH}"
                    echo "Git Commit: ${env.GIT_COMMIT}"
                    echo "Pull Request: ${env.CHANGE_ID ?: 'Not a PR'}"
                }

                sh 'git status --short'
            }
        }

        stage('Check Java Environment') {
            steps {
                sh '''
                    echo "========== JAVA =========="
                    echo "JAVA_HOME=$JAVA_HOME"
                    java -version

                    echo "========== JAVAC =========="
                    javac -version

                    echo "========== MAVEN =========="
                    mvn -version

                    echo "========== COMPILER =========="
                    which javac
                '''
            }
        }

        stage('Compile') {
            steps {
                echo 'Compiling Employee Management application'
                sh 'mvn -B clean compile'
            }
        }

        stage('Unit Testing') {
            steps {
                echo 'Running unit tests and JaCoCo coverage'

                sh '''
                    mvn -B \
                      org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
                      test \
                      org.jacoco:jacoco-maven-plugin:0.8.13:report
                '''
            }
        }

        stage('Full Test Suite') {
            when {
                expression {
                    env.DETECTED_BRANCH == 'main'
                }
            }
            steps {
                echo 'Running Full Test Suite'
                sh 'mvn -B verify'
            }
        }

        stage('Package Application') {
            when {
                expression {
                    env.DETECTED_BRANCH == 'main' ||
                    env.DETECTED_BRANCH ==~ /^release\/.+$/ ||
                    env.DETECTED_BRANCH ==~ /^hotfix\/.+$/
                }
            }
            steps {
                echo "Packaging application for ${env.DETECTED_BRANCH}"
                sh 'mvn -B package -DskipTests'
            }
        }

        stage('Archive Application') {
            when {
                expression {
                    env.DETECTED_BRANCH == 'main' ||
                    env.DETECTED_BRANCH ==~ /^release\/.+$/ ||
                    env.DETECTED_BRANCH ==~ /^hotfix\/.+$/
                }
            }
            steps {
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

            junit(
                testResults: 'target/surefire-reports/TEST-*.xml',
                allowEmptyResults: true
            )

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
            echo "SUCCESS: Pipeline completed for ${env.DETECTED_BRANCH}"
        }

        failure {
            echo "FAILURE: Pipeline failed for ${env.DETECTED_BRANCH}"
            echo 'Check Jenkins console output and test reports.'
        }

        cleanup {
            echo 'Pipeline execution completed.'
        }
    }
}
