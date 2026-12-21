pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        skipDefaultCheckout()
        timestamps()
    }

    parameters {
        choice(
            name: 'ENVIRONMENT',
            choices: ['uat', 'prod'],
            description: 'Select the target environment'
        )

        choice(
            name: 'ACTION',
            choices: ['plan', 'apply', 'destroy'],
            description: 'Select the Terraform action'
        )
    }

    environment {
        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
        AWS_DEFAULT_REGION = 'us-east-1'
    }

    stages {

        stage('Checkout Code') {
            steps {
                deleteDir()
                checkout scm
            }
        }

        stage('Verify Environment') {
            steps {
                echo "Selected Environment: ${params.ENVIRONMENT}"
                echo "Selected Action: ${params.ACTION}"

                sh 'terraform -version'
                sh 'aws sts get-caller-identity'
            }
        }

        stage('Terraform Init') {
            steps {
                dir("environments/${params.ENVIRONMENT}") {
                    sh 'terraform init -input=false'
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                dir("environments/${params.ENVIRONMENT}") {
                    sh 'terraform validate'
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                dir("environments/${params.ENVIRONMENT}") {
                    script {
                        if (params.ACTION == 'destroy') {
                            sh '''
                                terraform plan \
                                  -destroy \
                                  -lock-timeout=5m \
                                  -out=tfplan
                            '''
                        } else {
                            sh '''
                                terraform plan \
                                  -lock-timeout=5m \
                                  -out=tfplan
                            '''
                        }
                    }
                }
            }
        }

        stage('Manual Approval') {
            when {
                expression {
                    params.ACTION != 'plan'
                }
            }

            steps {
                timeout(time: 15, unit: 'MINUTES') {
                    input message: """
                    Environment: ${params.ENVIRONMENT}
                    Action: ${params.ACTION}

                    Do you approve this Terraform plan?
                    """,
                    ok: 'Approve'
                }
            }
        }

        stage('Terraform Apply') {
            when {
                expression {
                    params.ACTION != 'plan'
                }
            }

            steps {
                dir("environments/${params.ENVIRONMENT}") {
                    sh '''
                        terraform apply \
                          -lock-timeout=5m \
                          tfplan
                    '''
                }
            }
        }

        stage('Terraform Outputs') {
            when {
                expression {
                    params.ACTION == 'apply'
                }
            }

            steps {
                dir("environments/${params.ENVIRONMENT}") {
                    sh 'terraform output'
                }
            }
        }
    }

    post {
        success {
            echo "Terraform ${params.ACTION} completed successfully for ${params.ENVIRONMENT}"
        }

        failure {
            echo 'Terraform pipeline failed. Check console output.'
        }

        aborted {
            echo 'Terraform pipeline was aborted.'
        }

        always {
            deleteDir()
        }
    }
}