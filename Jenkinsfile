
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

//     environment {
//         SONAR_PROJECT_KEY = 'employee-management-api'
//         SONAR_PROJECT_NAME = 'EmployeeManagement'
//     }

//     stages {

//         // 1. Checkout
//         stage('Checkout') {
//             steps {
//                 checkout scm

//                 script {
//                     env.BUILD_BRANCH = sh(
//                         script: 'git rev-parse --abbrev-ref HEAD',
//                         returnStdout: true
//                     ).trim()

//                     echo "Checking out branch: ${env.BUILD_BRANCH}"
//                 }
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

//         // 3. Compile, Test and JaCoCo
//         stage('Compile and Test') {
//             steps {
//                 echo 'Compiling application and running unit tests'

//                 sh '''
//                     mvn -B clean \
//                     org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
//                     verify \
//                     org.jacoco:jacoco-maven-plugin:0.8.13:report
//                 '''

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
//                         curl --fail --silent --show-error \
//                         "$SONAR_HOST_URL/api/system/status"

//                         mvn -B \
//                         org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar \
//                         -Dsonar.projectKey=$SONAR_PROJECT_KEY \
//                         -Dsonar.projectName=$SONAR_PROJECT_NAME \
//                         -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
//                     '''
//                 }
//             }
//         }

//         // 5. Quality Gate
//         stage('Quality Gate') {
//             steps {
//                 echo 'Waiting for SonarQube Quality Gate'

//                 timeout(time: 5, unit: 'MINUTES') {

//                     script {
//                         def qualityGate = waitForQualityGate()

//                         echo "Quality Gate Status: ${qualityGate.status}"

//                         if (qualityGate.status != 'OK') {
//                             error "SonarQube Quality Gate failed: ${qualityGate.status}"
//                         }

//                         echo 'QUALITY GATE: PASSED'
//                     }
//                 }
//             }
//         }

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
//             echo "SUCCESS: Pipeline completed for ${env.BUILD_BRANCH}"
//         }

//         failure {
//             echo "FAILURE: Pipeline failed for ${env.BUILD_BRANCH}"
//             echo 'Check Jenkins console output and SonarQube connectivity.'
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
        timeout(time: 45, unit: 'MINUTES')
    }

    environment {
        // SonarQube
        SONAR_PROJECT_KEY = 'employee-management-api'
        SONAR_PROJECT_NAME = 'EmployeeManagement'

        // AWS ECR
        AWS_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '188046727787'
        ECR_REPOSITORY = 'employee-management-api'

        ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

        // Maven / JaCoCo
        MAVEN_OPTS = '-Xmx1024m'
    }

    stages {

        // // 1. CHECKOUT
        // stage('Checkout') {
        //     steps {
        //         checkout scm

        //         script {
        //             def branch = env.BRANCH_NAME ?: env.GIT_BRANCH ?: 'unknown'

        //             env.BUILD_BRANCH = branch
        //                 .replaceFirst(/^origin\//, '')
        //                 .replaceFirst(/^refs\/heads\//, '')
        //                 .replaceFirst(/^remotes\/origin\//, '')

        //             env.GIT_COMMIT_ID = sh(
        //                 script: 'git rev-parse --short=12 HEAD',
        //                 returnStdout: true
        //             ).trim()

        //             env.IMAGE_TAG = "build-${BUILD_NUMBER}-${env.GIT_COMMIT_ID}"
        //             env.IMAGE_URI = "${env.ECR_REGISTRY}/${env.ECR_REPOSITORY}:${env.IMAGE_TAG}"

        //             echo "Branch: ${env.BUILD_BRANCH}"
        //             echo "Commit: ${env.GIT_COMMIT_ID}"
        //             echo "Image: ${env.IMAGE_URI}"
        //         }
        //     }
        // }

// 1. CHECKOUT
stage('Checkout') {
    steps {
        script {
            // Capture Git plugin checkout information
            def scmVars = checkout scm

            def branch = scmVars.GIT_BRANCH ?: env.GIT_BRANCH ?: 'unknown'

            env.BUILD_BRANCH = branch
                .replaceFirst(/^refs\/remotes\/origin\//, '')
                .replaceFirst(/^remotes\/origin\//, '')
                .replaceFirst(/^origin\//, '')
                .replaceFirst(/^refs\/heads\//, '')

            env.GIT_COMMIT_ID = sh(
                script: 'git rev-parse --short=12 HEAD',
                returnStdout: true
            ).trim()

            env.IMAGE_TAG = "build-${BUILD_NUMBER}-${env.GIT_COMMIT_ID}"
            env.IMAGE_URI = "${env.ECR_REGISTRY}/${env.ECR_REPOSITORY}:${env.IMAGE_TAG}"

            echo "Branch: ${env.BUILD_BRANCH}"
            echo "Commit: ${env.GIT_COMMIT_ID}"
            echo "Image: ${env.IMAGE_URI}"
        }
    }
}


        // 2. CHECK JAVA AND MAVEN
        stage('Check Java Environment') {
            steps {
                sh '''
                    set -eu

                    echo "Checking Java..."
                    java -version

                    echo "Checking Java Compiler..."
                    javac -version

                    echo "Checking Maven..."
                    mvn -version
                '''
            }
        }

        // 3. COMPILE AND UNIT TEST
        stage('Compile and Unit Test') {
            steps {
                echo 'Compiling application and running unit tests...'

                sh '''
                    set -eu

                    mvn -B clean \
                        org.jacoco:jacoco-maven-plugin:0.8.13:prepare-agent \
                        test \
                        org.jacoco:jacoco-maven-plugin:0.8.13:report

                    test -f target/site/jacoco/jacoco.xml
                '''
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

        
// // 4. API INTEGRATION TESTING
// stage('API Integration Testing') {
//     when {
//         expression {
//             env.BUILD_BRANCH == 'develop' ||
//             env.BUILD_BRANCH == 'main' ||
//             env.BUILD_BRANCH ==~ /^release\/.+$/ ||
//             env.BUILD_BRANCH ==~ /^hotfix\/.+$/
//         }
//     }

//     steps {
//         echo 'Starting API Integration Testing...'

//         sh '''
//             set -eu

//             mvn -B -P integration-tests verify
//         '''

//         echo 'API Integration Testing completed successfully.'
//     }

//     post {
//         always {
//             junit(
//                 testResults: 'target/failsafe-reports/TEST-*.xml',
//                 allowEmptyResults: true
//             )
//         }
//     }
// }

// 4. API INTEGRATION TESTING
stage('API Integration Testing') {
    when {
        expression {
            env.BUILD_BRANCH in ['develop', 'main'] ||
            env.BUILD_BRANCH ==~ /^release\/.+$/ ||
            env.BUILD_BRANCH ==~ /^hotfix\/.+$/
        }
    }

    steps {
        echo "Starting API Integration Testing on ${env.BUILD_BRANCH}..."

        sh '''
            set -eu
            mvn -B -P integration-tests verify
        '''

        echo 'API Integration Testing completed successfully.'
    }

    post {
        always {
            junit(
                testResults: 'target/failsafe-reports/TEST-*.xml',
                allowEmptyResults: true
            )
        }
    }
}


        // // 5. SONARQUBE ANALYSIS
        // stage('SonarQube Analysis') {
        //     when {
        //         expression {
        //             env.BUILD_BRANCH == 'develop' ||
        //             env.BUILD_BRANCH == 'main' ||
        //             env.BUILD_BRANCH ==~ /^release\/.+$/ ||
        //             env.BUILD_BRANCH ==~ /^hotfix\/.+$/
        //         }
        //     }

        //     steps {
        //         echo 'Running SonarQube analysis...'

        //         withSonarQubeEnv('SonarQube') {
        //             sh '''
        //                 mvn -B \
        //                     org.sonarsource.scanner.maven:sonar-maven-plugin:5.0.0.4389:sonar \
        //                     -Dsonar.projectKey="$SONAR_PROJECT_KEY" \
        //                     -Dsonar.projectName="$SONAR_PROJECT_NAME" \
        //                     -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
        //             '''
        //         }
        //     }
        // }

        // // 6. SONARQUBE QUALITY GATE
        // stage('Quality Gate') {
        //     when {
        //         expression {
        //             env.BUILD_BRANCH == 'develop' ||
        //             env.BUILD_BRANCH == 'main' ||
        //             env.BUILD_BRANCH ==~ /^release\/.+$/ ||
        //             env.BUILD_BRANCH ==~ /^hotfix\/.+$/
        //         }
        //     }

        //     steps {
        //         timeout(time: 5, unit: 'MINUTES') {
        //             script {
        //                 def qualityGate = waitForQualityGate()

        //                 if (qualityGate.status != 'OK') {
        //                     error "SonarQube Quality Gate failed: ${qualityGate.status}"
        //                 }

        //                 echo 'SonarQube Quality Gate passed.'
        //             }
        //         }
        //     }
        // }

        // 7. PACKAGE APPLICATION
        // stage('Package Application') {
        //     when {
        //         expression {
        //             env.BUILD_BRANCH == 'main' ||
        //             env.BUILD_BRANCH ==~ /^release\/.+$/ ||
        //             env.BUILD_BRANCH ==~ /^hotfix\/.+$/
        //         }
        //     }

        //     steps {
        //         echo 'Packaging Employee Management API...'

        //         sh '''
        //             mvn -B -DskipTests package
        //         '''
        //     }
        // }
        // 7. PACKAGE APPLICATION
stage('Package Application') {
    when {
        expression {
            env.BUILD_BRANCH == 'main' ||
            env.BUILD_BRANCH ==~ /^release\/.+$/ ||
            env.BUILD_BRANCH ==~ /^hotfix\/.+$/
        }
    }

    steps {
        echo "Packaging Employee Management API for ${env.BUILD_BRANCH}..."

        sh '''
            set -eu

            mvn -B -DskipTests package

            echo "Checking generated JAR..."

            JAR_FILE=$(find target -maxdepth 1 \
                -type f \
                -name '*.jar' \
                ! -name '*.original' \
                -print -quit)

            if [ -z "$JAR_FILE" ]; then
                echo "ERROR: No executable JAR generated!"
                exit 1
            fi

            ls -lh "$JAR_FILE"

            echo "Application packaging completed successfully."
        '''
    }
}
        // 8. ARCHIVE JAR
        stage('Archive Application') {
            when {
                expression {
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    allowEmptyArchive: false,
                    fingerprint: true
                )

                echo 'JAR archived successfully.'
            }
        }

        // 9. BUILD AND PUSH IMAGE TO AWS ECR
        stage('Build and Push Docker Image to ECR') {
            when {
                expression {
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                echo 'Building and pushing image to AWS ECR...'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-ecr-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {

                    sh '''
                        set -eu

                        export AWS_DEFAULT_REGION="$AWS_REGION"

                        echo "Checking AWS identity..."

                        aws sts get-caller-identity

                        echo "Checking ECR repository..."

                        aws ecr describe-repositories \
                            --repository-names "$ECR_REPOSITORY" \
                            --region "$AWS_REGION"

                        echo "Authenticating with AWS ECR..."

                        ECR_PASSWORD=$(aws ecr get-login-password \
                            --region "$AWS_REGION")

                        echo "Building and pushing image using Jib..."

                        mvn -B -DskipTests \
                            com.google.cloud.tools:jib-maven-plugin:3.4.5:build \
                            -Dimage="$IMAGE_URI" \
                            -Djib.to.auth.username=AWS \
                            -Djib.to.auth.password="$ECR_PASSWORD"

                        unset ECR_PASSWORD

                        echo "Image pushed successfully: $IMAGE_URI"
                    '''
                }
            }
        }

        // 10. VERIFY ECR IMAGE
        stage('Verify ECR Image') {
            when {
                expression {
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                echo 'Verifying image in AWS ECR...'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-ecr-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {

                    sh '''
                        set -eu

                        export AWS_DEFAULT_REGION="$AWS_REGION"

                        aws ecr describe-images \
                            --repository-name "$ECR_REPOSITORY" \
                            --image-ids imageTag="$IMAGE_TAG" \
                            --region "$AWS_REGION"

                        echo "ECR image verification successful."
                        echo "Image: $IMAGE_URI"
                    '''
                }
            }
        }
    }

    // 11. POST ACTIONS
    post {

        always {
            echo 'Publishing test and coverage reports...'

            archiveArtifacts(
                artifacts: 'target/site/jacoco/**',
                allowEmptyArchive: true,
                fingerprint: true
            )
        }

        success {
            echo '======================================'
            echo 'PIPELINE EXECUTION SUCCESSFUL'
            echo "Branch: ${env.BUILD_BRANCH}"
            echo "Commit: ${env.GIT_COMMIT_ID}"
            echo "Image: ${env.IMAGE_URI ?: 'Not built'}"
            echo '======================================'
        }

        failure {
            echo '======================================'
            echo 'PIPELINE EXECUTION FAILED'
            echo "Branch: ${env.BUILD_BRANCH ?: 'unknown'}"
            echo 'Check Jenkins Console Output.'
            echo '======================================'
        }

        cleanup {
            echo 'Pipeline execution completed.'
        }
    }
}
