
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
        SONAR_PROJECT_KEY = 'employee-management-api'
        SONAR_PROJECT_NAME = 'EmployeeManagement'

        AWS_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '188046727787'
        ECR_REPOSITORY = 'employee-management-api'

        ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
    }

    stages {

        // 1. CHECKOUT
        stage('Checkout') {
            steps {
                checkout scm

                script {
                    def detectedBranch = env.BRANCH_NAME ?: env.GIT_BRANCH

                    if (!detectedBranch) {
                        detectedBranch = sh(
                            script: "git branch -r --contains HEAD | grep -v -- '->' | head -n 1",
                            returnStdout: true
                        ).trim()
                    }

                    env.BUILD_BRANCH = (detectedBranch ?: 'unknown')
                        .replaceFirst(/^origin\//, '')
                        .replaceFirst(/^remotes\/origin\//, '')

                    env.GIT_COMMIT_ID = sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG = "build-${BUILD_NUMBER}-${env.GIT_COMMIT_ID}"
                    env.IMAGE_URI = "${env.ECR_REGISTRY}/${env.ECR_REPOSITORY}:${env.IMAGE_TAG}"

                    echo "Branch: ${env.BUILD_BRANCH}"
                    echo "Commit: ${env.GIT_COMMIT_ID}"
                    echo "Docker Image: ${env.IMAGE_URI}"
                }
            }
        }

        // 2. CHECK JAVA ENVIRONMENT
        stage('Check Java Environment') {
            steps {
                sh '''
                    set -eu

                    echo "Checking Java Environment..."
                    echo "JAVA_HOME=$JAVA_HOME"

                    java -version
                    javac -version
                    mvn -version

                    java -version 2>&1 | grep '21'
                    javac -version 2>&1 | grep '21'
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
                        verify \
                        org.jacoco:jacoco-maven-plugin:0.8.13:report

                    test -s target/jacoco.exec
                    test -f target/site/jacoco/jacoco.xml
                    test -f target/site/jacoco/index.html
                '''

                echo 'Compilation and unit tests completed.'
            }

            post {
                always {
                    junit(
                        testResults: 'target/surefire-reports/TEST-*.xml',
                        allowEmptyResults: false
                    )
                }
            }
        }

        // 4. API INTEGRATION TESTING
        // Requires Maven Failsafe configuration in pom.xml.
        stage('API Integration Testing') {
            when {
                expression {
                    env.BUILD_BRANCH == 'develop' ||
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                echo 'Running API integration tests...'

                sh '''
                    set -eu
                    mvn -B failsafe:integration-test failsafe:verify
                '''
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

        // 5. PACKAGE APPLICATION
        stage('Package Application') {
            when {
                expression {
                    env.BUILD_BRANCH == 'develop' ||
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                echo "Packaging application for ${env.BUILD_BRANCH}..."

                sh '''
                    set -eu

                    mvn -B -DskipTests package

                    JAR_FILE=$(find target -maxdepth 1 \
                        -type f \
                        -name '*.jar' \
                        ! -name '*.original' \
                        -print -quit)

                    if [ -z "$JAR_FILE" ]; then
                        echo "ERROR: Executable JAR not found!"
                        exit 1
                    fi

                    echo "Generated JAR:"
                    ls -lh "$JAR_FILE"

                    jar tf "$JAR_FILE" | grep -q '^BOOT-INF/'

                    echo "Application packaging completed."
                '''
            }
        }

        // 6. ARCHIVE APPLICATION
        stage('Archive Application') {
            when {
                expression {
                    env.BUILD_BRANCH == 'develop' ||
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                echo 'Archiving application JAR...'

                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    excludes: 'target/*.original',
                    allowEmptyArchive: false,
                    fingerprint: true
                )

                echo 'Application JAR archived successfully.'
            }
        }

        // 7. BUILD AND PUSH DOCKER IMAGE TO AWS ECR
        stage('Build and Push Docker Image to ECR') {
            when {
                expression {
                    env.BUILD_BRANCH == 'develop' ||
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                echo "Building Docker image: ${env.IMAGE_URI}"

                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-creds']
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

                        echo "Logging into AWS ECR..."
                        aws ecr get-login-password \
                            --region "$AWS_REGION" |
                        docker login \
                            --username AWS \
                            --password-stdin \
                            "$ECR_REGISTRY"

                        echo "Building Docker image..."
                        docker build -t "$IMAGE_URI" .

                        echo "Pushing Docker image..."
                        docker push "$IMAGE_URI"

                        echo "Docker image pushed successfully."
                        echo "Image URI: $IMAGE_URI"
                    '''
                }
            }
        }

        // 8. VERIFY DOCKER IMAGE IN ECR
        stage('Verify ECR Image') {
            when {
                expression {
                    env.BUILD_BRANCH == 'develop' ||
                    env.BUILD_BRANCH == 'main' ||
                    env.BUILD_BRANCH ==~ /^release\/.+$/ ||
                    env.BUILD_BRANCH ==~ /^hotfix\/.+$/
                }
            }

            steps {
                echo 'Verifying Docker image in AWS ECR...'

                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'aws-creds']
                ]) {
                    sh '''
                        set -eu

                        export AWS_DEFAULT_REGION="$AWS_REGION"

                        aws ecr describe-images \
                            --repository-name "$ECR_REPOSITORY" \
                            --image-ids imageTag="$IMAGE_TAG" \
                            --region "$AWS_REGION"

                        echo "ECR image verification successful."
                    '''
                }
            }
        }
    }

    // 9. POST ACTIONS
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
            echo "SUCCESS: Pipeline completed for ${env.BUILD_BRANCH ?: 'unknown'}"
            echo "Git Commit: ${env.GIT_COMMIT_ID ?: 'unknown'}"
            echo "ECR Image: ${env.IMAGE_URI ?: 'not built'}"
        }

        failure {
            echo "FAILURE: Pipeline failed for ${env.BUILD_BRANCH ?: 'unknown'}"
            echo 'Check Jenkins Console Output for errors.'
        }

        cleanup {
            echo 'Pipeline execution completed.'
        }
    }
}
