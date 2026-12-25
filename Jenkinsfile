pipeline {
  agent any
  triggers { githubPush() }
  environment { IMAGE = "demo-app:${BUILD_NUMBER}" }
  stages {
    stage('Build')  { steps { sh 'docker build -t $IMAGE .' } }
    stage('Test')   { steps { sh 'docker run --rm $IMAGE python -c "import app"' } }
    stage('Deploy') { steps { sh './deploy.sh $IMAGE' } }
  }
}
