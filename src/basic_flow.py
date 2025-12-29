from prefect import flow, task
from prefect.task_runners import ConcurrentTaskRunner


@task
def echo(value: str) -> str:
    return value


@flow(name="basic-echo", log_prints=True, task_runner=ConcurrentTaskRunner())
def basic_flow() -> None:
    messages = ["hello", "from", "prefect"]
    futures = [echo.submit(message) for message in messages]
    for future in futures:
        print(future.result())


if __name__ == "__main__":
    basic_flow()
