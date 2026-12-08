using System.Collections;
using UnityEngine;
using UnityEngine.Events;

public class Shooter : MonoBehaviour
{
    [SerializeField] private Animator animator;
    [SerializeField] private float cycleDuration;
    [SerializeField] private float delayForShotSync;

    [Header("Carga energetica")]
    [SerializeField] private float chargeDuration = 2f;

    public UnityEvent onCharge;
    public UnityEvent onShoot;

    private float timer = 0f;

    void Start()
    {
        animator = GetComponent<Animator>();
    }

    void Update()
    {
        timer += Time.deltaTime;

        if (timer >= cycleDuration)
        {
            animator.SetTrigger("triggerAnim");
            timer = 0;

            StartCoroutine(WaitForShot());
        }
    }

    IEnumerator WaitForShot()
    {
        float actualChargeDuration = Mathf.Clamp(
            chargeDuration, 0f, delayForShotSync
        );

        //esperar hasta el comienzo de la carga
        yield return new WaitForSeconds(
            delayForShotSync - actualChargeDuration
        );

        onCharge?.Invoke();

        //esperar mientras el arma acumula energia
        yield return new WaitForSeconds(
            actualChargeDuration
        );

        onShoot?.Invoke();
    }
}
