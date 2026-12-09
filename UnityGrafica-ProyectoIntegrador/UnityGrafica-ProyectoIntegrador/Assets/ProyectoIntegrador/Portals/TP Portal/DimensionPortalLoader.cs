using UnityEngine;
using UnityEngine.SceneManagement;

public class DimensionPortalLoader : MonoBehaviour
{
    [SerializeField]
    private string dimensionSceneName =
        "PL_06_AlternativeDimension";

    private void Start()
    {
        if (!SceneManager.GetSceneByName(dimensionSceneName).isLoaded)
        {
            SceneManager.LoadSceneAsync(
                dimensionSceneName,
                LoadSceneMode.Additive
            );
        }
    }
}
