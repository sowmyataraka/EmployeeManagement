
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
    }

    environment {

        // SonarQube Configuration
        SONAR_PROJECT_KEY = 'employee-management-api'
        SONAR_PROJECT_NAME = 'EmployeeManagement'

        // AWS ECR Configuration
        AWS_REGION = 'eu-west-2'
        AWS_ACCOUNT_ID = 'REPLACE_WITH_12_DIGIT_AWS_ACCOUNT_ID'
        ECR_REPOSITORY = 'employee-management-api'
        ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
    }

    stages {

        // 1. Checkout Source Code
        stage('Checkout') {
            steps {
                checkout scm

                script {
                    env.BUILD_BRANCH = env.BRANCH_NAME ?: 'unknown'

                    env.GIT_COMMIT_ID = sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()

                    // Unique image version
                    env.IMAGE_TAG = "build-${BUILD_NUMBER}-${env.GIT_COMMIT_ID}"

                    env.IMAGE_URI =
                        "${env.ECR_REGISTRY}/${env.ECR_REPOSITORY}:${env.IMAGE_TAG}"

                    echo "Branch: ${env.BUILD_BRANCH}"
                    echo "Git Commit: ${env.GIT_COMMIT_ID}"
                    echo "Build Number: ${BUILD_NUMBER}"
                    echo "Image Tag: ${env.IMAGE_TAG}"
                    echo "Image URI: ${env.IMAGE_URI}"
                }
            }
        }

        // 2. Check Java and Maven
        stage('Check Java Environment') {
            steps {
                echo 'Checking Java and Maven versions'

                sh '''
                    echo "========== JAVA ENVIRONMENT =========="
                    echo "JAVA_HOME=$JAVA_HOME"

                    java -version
                    javac -version
                    mvn -version
                '''
            }
        }

        // 3. Compile, Test and JaCoCo
        stage('Compile and Test') {
            steps {
                echo 'Compiling application and running tests'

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

        // 4. API Integration Testing
        stage('API Integration Testing') {
            when {
                anyOf {
                    branch 'develop'
                    branch 'release/*'
                    branch 'main'
                    branch 'hotfix/*'
                }
            }

            steps {
                echo 'Integration testing stage'
                echo 'Integration tests are not implemented yet'
            }
        }

        // 5. SonarQube Analysis
        // Enable after configuring SonarQube in Jenkins

        // stage('SonarQube Analysis') {
        //     steps {
        //         withSonarQubeEnv('sonar-server') {
        //             sh '''
        //                 mvn -B \
        //                 org.sonarsource.scanner.maven:sonar-maven-plugin:5.2.0.4988:sonar \
        //                 -Dsonar.projectKey=$SONAR_PROJECT_KEY \
        //                 -Dsonar.projectName=$SONAR_PROJECT_NAME \
        //                 -Dsonar.coverage.jacoco.xmlReportPaths=target/site/jacoco/jacoco.xml
        //             '''
        //         }
        //     }
        // }

        // 6. Package Application
        stage('Package Application') {
            when {
                anyOf {
                    branch 'release/*'
                    branch 'main'
                    branch 'hotfix/*'
                }
            }

            steps {
                echo 'Packaging Employee Management application'

                sh 'mvn -B package -DskipTests'
            }
        }

        // 7. Archive Application JAR
        stage('Archive Application') {
            when {
                anyOf {
                    branch 'release/*'
                    branch 'main'
                    branch 'hotfix/*'
                }
            }

            steps {
                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    fingerprint: true
                )
            }
        }

        // 8. Build and Push Image to AWS ECR using Jib
        stage('Build and Push Docker Image to ECR') {
            when {
                anyOf {
                    branch 'release/*'
                    branch 'main'
                    branch 'hotfix/*'
                }
            }

            steps {
                echo 'Starting Docker-daemon-free image build using Jib'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-ecr-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {

                    sh '''
                        set +x
                        set -eu

                        export AWS_DEFAULT_REGION="$AWS_REGION"

                        echo "Checking AWS identity"

                        aws sts get-caller-identity

                        echo "Checking ECR repository"

                        aws ecr describe-repositories \
                            --region "$AWS_REGION" \
                            --repository-names "$ECR_REPOSITORY" \
                            >/dev/null

                        echo "Authenticating with AWS ECR"

                        ECR_PASSWORD=$(aws ecr get-login-password \
                            --region "$AWS_REGION")

                        echo "Building and pushing image with Jib"

                        mvn -B -DskipTests \
                            -Dimage="$IMAGE_URI" \
                            -Djib.to.auth.username=AWS \
                            -Djib.to.auth.password="$ECR_PASSWORD" \
                            com.google.cloud.tools:jib-maven-plugin:3.4.5:build

                        unset ECR_PASSWORD

                        echo "Image successfully pushed to ECR"
                        echo "Image: $IMAGE_URI"
                    '''
                }
            }
        }

        // 9. Verify Image in AWS ECR
        stage('Verify ECR Image') {
            when {
                anyOf {
                    branch 'release/*'
                    branch 'main'
                    branch 'hotfix/*'
                }
            }

            steps {
                echo 'Verifying pushed image in AWS ECR'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-ecr-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {

                    sh '''
                        set +x
                        set -eu

                        export AWS_DEFAULT_REGION="$AWS_REGION"

                        aws ecr describe-images \
                            --region "$AWS_REGION" \
                            --repository-name "$ECR_REPOSITORY" \
                            --image-ids imageTag="$IMAGE_TAG"

                        echo "======================================"
                        echo "IMAGE VERIFICATION SUCCESSFUL"
                        echo "IMAGE: $IMAGE_URI"
                        echo "======================================"
                    '''
                }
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
            echo "SUCCESS: Pipeline completed for ${env.BUILD_BRANCH}"
            echo "Git Commit: ${env.GIT_COMMIT_ID}"
            echo "ECR Image: ${env.IMAGE_URI}"
        }

        failure {
            echo "FAILURE: Pipeline failed for ${env.BUILD_BRANCH}"
            echo 'Check Jenkins console output, AWS ECR permissions and build logs.'
        }

        cleanup {
            echo 'Pipeline execution completed'
        }
    }
}
