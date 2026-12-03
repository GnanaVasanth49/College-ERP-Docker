pipeline {
    agent any

    environment {
        IMAGE_NAME = 'college-erp'
        CONTAINER_NAME = 'college-erp-container'

        HOST_PORT = '8000'
        CONTAINER_PORT = '8000'

        DB_VOLUME = 'college_erp_data'
    }

    options {
        skipDefaultCheckout(true)
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Image') {
            steps {
                sh 'docker build -t "$IMAGE_NAME:$BUILD_NUMBER" .'
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
                        docker rm -f "$CONTAINER_NAME"
                    fi

                    docker run -d \
                        --name "$CONTAINER_NAME" \
                        --restart unless-stopped \
                        -p "$HOST_PORT:$CONTAINER_PORT" \
                        -e DB_PATH=/data/db.sqlite3 \
                        -v "$DB_VOLUME:/data" \
                        "$IMAGE_NAME:$BUILD_NUMBER"
                '''
            }
        }

        stage('Verify Deployment') {
            steps {
                sh '''
                    echo "Checking ERP container..."

                    for i in $(seq 1 15); do
                        if docker exec "$CONTAINER_NAME" python -c \
                            "import socket; s=socket.create_connection(('127.0.0.1', 8000), 3); s.close()"
                        then
                            echo "ERP application is responding!"
                            exit 0
                        fi

                        echo "Waiting for Django to start..."
                        sleep 2
                    done

                    echo "Deployment verification failed!"
                    docker logs "$CONTAINER_NAME"
                    exit 1
                '''
            }
        }
    }
}
