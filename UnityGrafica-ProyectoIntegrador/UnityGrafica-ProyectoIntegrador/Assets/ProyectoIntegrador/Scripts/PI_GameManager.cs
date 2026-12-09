using UnityEngine;
using UnityEngine.SceneManagement;

public class PI_GameManager : MonoBehaviour
{
    public static PI_GameManager instance;

    [SerializeField] private KeyCode nextSceneKey;
    [SerializeField] private KeyCode prevSceneKey;
    [SerializeField] private KeyCode restartKey;

    [Header("Escenas especiales")]
    [SerializeField] private string portalsScene = "PL_06";

    [SerializeField]
    private string alternativeScene =
        "PL_06_AlternativeDimension";

    private void Awake()
    {
        if (instance == null)
        {
            instance = this;
            DontDestroyOnLoad(gameObject);
        }
        else
        {
            Destroy(gameObject);
        }
    }

    private void Update()
    {
        if (Input.GetKeyDown(nextSceneKey))
            GoToNextScene();

        if (Input.GetKeyDown(prevSceneKey))
            GoToPrevScene();

        if (Input.GetKeyDown(restartKey))
            RestartScene();
    }

    private void GoToNextScene()
    {
        ChangeScene(1);
    }

    private void GoToPrevScene()
    {
        ChangeScene(-1);
    }

    private void ChangeScene(int direction)
    {
        int index = GetCurrentExerciseIndex();
        int count = SceneManager.sceneCountInBuildSettings;

        for (int i = 0; i < count; i++)
        {
            index = (index + direction + count) % count;

            string path =
                SceneUtility.GetScenePathByBuildIndex(index);

            string sceneName =
                System.IO.Path.GetFileNameWithoutExtension(path);

            if (sceneName != alternativeScene)
            {
                SceneManager.LoadScene(index);
                return;
            }
        }
    }

    private int GetCurrentExerciseIndex()
    {
        Scene currentScene = SceneManager.GetActiveScene();

        if (currentScene.name == alternativeScene)
        {
            for (int i = 0;
                 i < SceneManager.sceneCountInBuildSettings;
                 i++)
            {
                string path =
                    SceneUtility.GetScenePathByBuildIndex(i);

                string sceneName =
                    System.IO.Path.GetFileNameWithoutExtension(path);

                if (sceneName == portalsScene)
                    return i;
            }
        }

        return currentScene.buildIndex;
    }

    private void RestartScene()
    {
        Scene currentScene = SceneManager.GetActiveScene();

        if (currentScene.name == alternativeScene)
        {
            SceneManager.LoadScene(portalsScene, LoadSceneMode.Single);
            return;
        }

        SceneManager.LoadScene(currentScene.buildIndex);
    }
}
